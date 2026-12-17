<?php

declare(strict_types=1);

namespace PublicProjects\CeskoRodneCislo;

use JsonSerializable;
use Stringable;

/**
 * A Birth Number / National Identification Number (Czech Republic) that has passed validate(), held
 * in its compact form, together with the static methods that validate one.
 *
 * Rodné číslo (RČ) (Česko). YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or
 * ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first
 * nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the
 * serials of a day ran out.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate cesko-rodne-cislo: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * CeskoRodneCislo::validate('736028/5163'); // null
 * CeskoRodneCislo::parse('736028/5163')->value(); // '7360285163'
 * ```
 */
final class CeskoRodneCislo implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Birth Number / National Identification Number (Czech Republic). The value is
     * first reduced to its compact() form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     * - ErrorKind::Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
     * validate() calls this first, and CeskoRodneCislo stores its result. It never fails on a string:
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
     * True when $other is a CeskoRodneCislo holding the same compact form.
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
        // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
        $e = self::checkDigits($s, [9, 10]);
        if ($e !== null) {
            return $e;
        }
        // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
        $yy = self::field(substr($s, 0, 2));
        $month = self::field(substr($s, 2, 2));
        $day = self::field(substr($s, 4, 2));
        // The nine-digit form was only issued before 1954; a nine-digit number with a year of
        // 54 or above is not a shape that exists (Structure).
        if (strlen($s) === 9 && $yy >= 54) {
            return ErrorKind::Structure;
        }
        // Women have 50 added to the month; remove it.
        if ($month > 50) {
            $month -= 50;
        }
        // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
        // remove that too (a woman's month can thus be 71-82).
        if ($month > 20) {
            $month -= 20;
        }
        // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
        // the 2000s; everything else is from the 1900s.
        $year = strlen($s) === 10 && $yy < 54 ? 2000 + $yy : 1900 + $yy;
        // The full date must exist in that year (else Date).
        if (!self::isCalendarDate($year, $month, $day)) {
            return ErrorKind::Date;
        }
        // The old nine-digit numbers have no check digit, so a valid date is all there is.
        if (strlen($s) === 9) {
            return null;
        }
        // Positions 1-9 and the check digit in position 10.
        $first9 = self::number(substr($s, 0, 9));
        $check = self::number(substr($s, 9));
        // The check digit makes the whole ten-digit number divisible by 11. When the first nine
        // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
        // a check of 0 instead. Neither case holding is a Checksum error.
        if (self::number($s) % 11 === 0 || ($first9 % 11 === 10 && $check === 0)) {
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
