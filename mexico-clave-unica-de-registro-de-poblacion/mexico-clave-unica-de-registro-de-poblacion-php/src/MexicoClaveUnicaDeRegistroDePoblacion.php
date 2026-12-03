<?php

declare(strict_types=1);

namespace PublicProjects\MexicoClaveUnicaDeRegistroDePoblacion;

use JsonSerializable;
use Stringable;

/**
 * A Unique Population Registry Code (CURP) (Mexico) that has passed validate(), held in its compact
 * form, together with the static methods that validate one.
 *
 * Clave Única de Registro de Población (CURP) (México). Eighteen characters: four letters, YYMMDD,
 * a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character,
 * and a check digit from the position-weighted (18 down to 2) values in
 * 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate mexico-clave-unica-de-registro-de-poblacion: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * MexicoClaveUnicaDeRegistroDePoblacion::validate('GODE561231HDFRRN00'); // null
 * MexicoClaveUnicaDeRegistroDePoblacion::parse('GODE561231HDFRRN00')->value(); // 'GODE561231HDFRRN00'
 * ```
 */
final class MexicoClaveUnicaDeRegistroDePoblacion implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Unique Population Registry Code (CURP) (Mexico). The value is first reduced to
     * its compact() form; the rules then run in order and the first one broken is returned. The
     * errors this identifier can report, in that order:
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
     * The identifier as the validator reads it: separators removed (none; the value is taken
     * exactly as given); nothing else is touched.
     *
     * validate() calls this first, and MexicoClaveUnicaDeRegistroDePoblacion stores its result. It never fails on a string:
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
     * True when $other is a MexicoClaveUnicaDeRegistroDePoblacion holding the same compact form.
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
        $n = strlen($s);
        // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
        // else (lower case, spaces, punctuation) is Characters. Ñ is the two UTF-8 bytes C3 91.
        if ($n === 0) {
            return ErrorKind::Characters;
        }
        for ($i = 0; $i < $n; $i++) {
            $c = ord($s[$i]);
            if (($c >= 0x30 && $c <= 0x39) || ($c >= 0x41 && $c <= 0x5A)) {
                continue;
            }
            if ($c === 0xC3 && $i + 1 < $n && ord($s[$i + 1]) === 0x91) {
                $i++;
                continue;
            }
            return ErrorKind::Characters;
        }
        // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
        if (self::charCount($s) !== 18) {
            return ErrorKind::Length;
        }
        // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
        // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
        if ($n !== 18) {
            return ErrorKind::Structure;
        }
        // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
        // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
        // consonants of the names (five letters together), 17 a digit or letter that tells apart
        // people with the same data (and marks the century), 18 the check digit.
        $shape = self::isUpper(substr($s, 0, 4))
            && self::isDigits(substr($s, 4, 6))
            && in_array($s[10], ['H', 'M', 'X'], true)
            && self::isUpper(substr($s, 11, 5))
            && self::isUpperAlnum($s[16])
            && self::isDigits($s[17]);
        // A character of the right kind in the wrong place is Structure.
        if (!$shape) {
            return ErrorKind::Structure;
        }
        // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
        // here, so 29 February is accepted for any year; an impossible day is Date.
        if (!self::isMonthDay(self::field(substr($s, 6, 2)), self::field(substr($s, 8, 2)))) {
            return ErrorKind::Date;
        }
        // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
        // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
        // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
        $sum = 0;
        for ($i = 0; $i < 17; $i++) {
            $c = ord($s[$i]);
            if ($c <= 0x39) {
                $value = $c - 0x30;
            } elseif ($c <= 0x4E) {
                $value = $c - 0x41 + 10;
            } else {
                $value = $c - 0x41 + 11;
            }
            $sum += $value * (18 - $i);
        }
        // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
        return (10 - $sum % 10) % 10 === ord($s[17]) - 0x30 ? null : ErrorKind::Checksum;
    }

    private static function compactUnchecked(string $value): string
    {
        // A CURP has no separators to strip, so the value is used exactly as given.
        return $value;
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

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
     * True when $s is non-empty and every byte is an ASCII upper-case letter.
     */
    private static function isUpper(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if ($b < 0x41 || $b > 0x5A) {
                return false;
            }
        }
        return true;
    }

    /**
     * True when $s is non-empty and every byte is an ASCII digit or upper-case letter.
     */
    private static function isUpperAlnum(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if (!(($b >= 0x30 && $b <= 0x39) || ($b >= 0x41 && $b <= 0x5A))) {
                return false;
            }
        }
        return true;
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

    /**
     * True when month and day could be a real day in some year: February allows 29, because the
     * century of a two-digit year is not always known.
     */
    private static function isMonthDay(int $month, int $day): bool
    {
        return self::isCalendarDate(2000, $month, $day);
    }

    /**
     * The number of Unicode characters in $s, as Rust's chars().count(): every byte that does not
     * continue a UTF-8 sequence starts a character.
     */
    private static function charCount(string $s): int
    {
        $count = 0;
        $n = strlen($s);
        for ($i = 0; $i < $n; $i++) {
            if ((ord($s[$i]) & 0xC0) !== 0x80) {
                $count++;
            }
        }
        return $count;
    }
}
