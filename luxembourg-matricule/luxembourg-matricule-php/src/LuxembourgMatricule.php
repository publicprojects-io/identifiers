<?php

declare(strict_types=1);

namespace PublicProjects\LuxembourgMatricule;

use JsonSerializable;
use Stringable;

/**
 * A National Identification Number (Matricule) (Luxembourg) that has passed validate(), held in its
 * compact form, together with the static methods that validate one.
 *
 * Numéro d'Identification Nationale (Matricule) (Luxembourg). Thirteen digits: the date of birth
 * YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff
 * check digit over the same eleven digits.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate luxembourg-matricule: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * LuxembourgMatricule::validate('1893 1201 05732'); // null
 * LuxembourgMatricule::parse('1893 1201 05732')->value(); // '1893120105732'
 * ```
 */
final class LuxembourgMatricule implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a National Identification Number (Matricule) (Luxembourg). The value is first
     * reduced to its compact() form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     * - ErrorKind::Date: the embedded date of birth is not a real calendar date.
     * - ErrorKind::Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
     *
     * @param string $value the identifier as typed or stored, with or without separators
     * @return ErrorKind|null null when every rule passes, otherwise the first rule broken. A
     *     passing value is well formed; it is not proof that the identifier was issued.
     */
    public static function validate(string $value): ?ErrorKind
    {
        // Separators are removed first, then the identifier's own rules run on what remains.
        return self::validateCompact(self::compactUnchecked($value));
    }

    /**
     * True when validate() accepts the identifier.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function isValid(string $value): bool
    {
        return self::validate($value) === null;
    }

    /**
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
     * touched.
     *
     * validate() calls this first, and LuxembourgMatricule stores its result. It never fails on a string:
     * validation, not normalization, decides whether a value is acceptable. Applying it twice
     * gives the same result as applying it once.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function compact(string $value): string
    {
        return self::compactUnchecked($value);
    }

    /**
     * Validates the identifier and keeps its compact() form.
     *
     * @param string $value the identifier as typed or stored
     * @throws IdentifierException naming the first rule broken
     */
    public static function parse(string $value): self
    {
        $error = self::validate($value);
        if ($error !== null) {
            throw new IdentifierException($error);
        }
        return new self(self::compactUnchecked($value));
    }

    /**
     * Like parse(), but returns null instead of throwing for an invalid value.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function tryParse(string $value): ?self
    {
        return self::isValid($value) ? new self(self::compactUnchecked($value)) : null;
    }

    /**
     * The identifier in its compact() form.
     */
    public function value(): string
    {
        return $this->value;
    }

    /**
     * True when $other is a LuxembourgMatricule holding the same compact form.
     */
    public function equals(mixed $other): bool
    {
        return $other instanceof self && $other->value === $this->value;
    }

    /**
     * The compact() form, without separators.
     */
    public function __toString(): string
    {
        return $this->value;
    }

    /**
     * The compact() form, so json_encode() writes the identifier as a string.
     */
    public function jsonSerialize(): string
    {
        return $this->value;
    }

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static function validateCompact(string $s): ?ErrorKind
    {
        // Only digits (else Characters), exactly thirteen (else Length).
        $e = self::checkDigits($s, [13]);
        if ($e !== null) {
            return $e;
        }
        // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
        // date must exist (else Date).
        if (
            !self::isCalendarDate(
                self::field(substr($s, 0, 4)),
                self::field(substr($s, 4, 2)),
                self::field(substr($s, 6, 2)),
            )
        ) {
            return ErrorKind::Date;
        }
        // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
        // together must pass the Luhn test.
        $luhn = self::luhnValid(substr($s, 0, 12));
        // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
        // digit), so it is tested on those eleven followed by the last digit.
        $verhoeff = self::verhoeffValid(substr($s, 0, 11) . substr($s, 12));
        // Both check digits must hold; either failing is Checksum.
        return $luhn && $verhoeff ? null : ErrorKind::Checksum;
    }

    /**
     * Separators removed; see compact().
     */
    private static function compactUnchecked(string $value): string
    {
        return self::stripSeparators($value);
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

    /**
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
     */
    private static function stripSeparators(string $value): string
    {
        return str_replace([' ', '.', '-', '/'], '', $value);
    }

    /**
     * True when $s is non-empty and every byte is an ASCII digit.
     */
    private static function isDigits(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if ($b < 0x30 || $b > 0x39) {
                return false;
            }
        }
        return true;
    }

    /**
     * Every byte a digit (else Characters), and one of the allowed lengths (else Length).
     *
     * @param list<int> $lengths
     */
    private static function checkDigits(string $s, array $lengths): ?ErrorKind
    {
        if (!self::isDigits($s)) {
            return ErrorKind::Characters;
        }
        if (!in_array(strlen($s), $lengths, true)) {
            return ErrorKind::Length;
        }
        return null;
    }

    /**
     * The decimal value of an all-digit string; a value too large saturates.
     */
    private static function number(string $s): int
    {
        $n = 0;
        $len = strlen($s);
        for ($i = 0; $i < $len; $i++) {
            $d = (ord($s[$i]) - 0x30) & 0xFF;
            $n = $n > intdiv(PHP_INT_MAX - $d, 10) ? PHP_INT_MAX : $n * 10 + $d;
        }
        return $n;
    }

    /**
     * The decimal value of a short all-digit field (a day, a month, a year); saturates at the
     * largest 32-bit unsigned value, as Rust's u32 does.
     */
    private static function field(string $s): int
    {
        return min(self::number($s), 0xFFFFFFFF);
    }

    /**
     * True when $digits (check digit last) passes the Luhn check (ISO/IEC 7812-1).
     */
    private static function luhnValid(string $digits): bool
    {
        if (!self::isDigits($digits)) {
            return false;
        }
        $sum = 0;
        $n = strlen($digits);
        for ($i = 0; $i < $n; $i++) {
            $d = ord($digits[$n - 1 - $i]) - 0x30;
            if ($i % 2 === 1) {
                $d *= 2;
                if ($d > 9) {
                    $d -= 9;
                }
            }
            $sum += $d;
        }
        return $sum % 10 === 0;
    }

    /**
     * True when $digits (check digit last) passes the Verhoeff check.
     */
    private static function verhoeffValid(string $digits): bool
    {
        $d = [
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
            [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
            [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
            [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
            [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
            [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
            [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
            [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
            [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
            [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
        ];
        $p = [
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
            [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
            [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
            [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
            [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
            [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
            [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
            [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
        ];
        if (!self::isDigits($digits)) {
            return false;
        }
        $c = 0;
        $n = strlen($digits);
        for ($i = 0; $i < $n; $i++) {
            $c = $d[$c][$p[$i % 8][ord($digits[$n - 1 - $i]) - 0x30]];
        }
        return $c === 0;
    }

    /**
     * True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
     */
    private static function isCalendarDate(int $year, int $month, int $day): bool
    {
        $leap = ($year % 4 === 0 && $year % 100 !== 0) || $year % 400 === 0;
        $last = match ($month) {
            1, 3, 5, 7, 8, 10, 12 => 31,
            4, 6, 9, 11 => 30,
            2 => $leap ? 29 : 28,
            default => 0,
        };
        return $day >= 1 && $day <= $last;
    }
}
