<?php

declare(strict_types=1);

namespace PublicProjects\BelgiqueNumeroDeRegistreNational;

use JsonSerializable;
use Stringable;

/**
 * A National Register Number (NRN) (Belgium) that has passed validate(), held in its compact form,
 * together with the static methods that validate one.
 *
 * Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien). Eleven
 * digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal
 * to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000
 * or later. The century is not written, so both are tried. A month or day of 00 is allowed for an
 * unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never
 * issued.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate belgique-numero-de-registre-national: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * BelgiqueNumeroDeRegistreNational::validate('85.07.30-033.28'); // null
 * BelgiqueNumeroDeRegistreNational::parse('85.07.30-033.28')->value(); // '85073003328'
 * ```
 */
final class BelgiqueNumeroDeRegistreNational implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a National Register Number (NRN) (Belgium). The value is first reduced to its
     * compact() form; the rules then run in order and the first one broken is returned. The errors
     * this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     * - ErrorKind::Date: the embedded date of birth is not a real calendar date.
     * - ErrorKind::Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
     * validate() calls this first, and BelgiqueNumeroDeRegistreNational stores its result. It never fails on a string:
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
     * True when $other is a BelgiqueNumeroDeRegistreNational holding the same compact form.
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
        // Only digits (else Characters), exactly eleven (else Length).
        $e = self::checkDigits($s, [11]);
        if ($e !== null) {
            return $e;
        }
        // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
        $month = self::field(substr($s, 2, 2));
        $day = self::field(substr($s, 4, 2));
        // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
        // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
        // month, giving 20-32 or 40-52. Any other month value is a Date error.
        if ($month > 12 && !($month >= 20 && $month <= 32) && !($month >= 40 && $month <= 52)) {
            return ErrorKind::Date;
        }
        // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
        // against a calendar because of these placeholder values.
        if ($day > 31) {
            return ErrorKind::Date;
        }
        // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
        // which is a Structure error rather than a date or checksum problem.
        if (self::field(substr($s, 6, 3)) === 0) {
            return ErrorKind::Structure;
        }
        // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
        $check = self::number(substr($s, 9));
        $base = self::number(substr($s, 0, 9));
        // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
        $expected = static fn (int $n): int => 97 - ($n % 97);
        // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
        // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
        // number is valid if either form matches; neither matching is a Checksum error.
        if ($check === $expected($base) || $check === $expected(2_000_000_000 + $base)) {
            return null;
        }
        return ErrorKind::Checksum;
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
}
