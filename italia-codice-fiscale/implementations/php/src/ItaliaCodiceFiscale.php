<?php

declare(strict_types=1);

namespace PublicProjects\ItaliaCodiceFiscale;

use JsonSerializable;
use Stringable;

/**
 * A Italian Fiscal Code (CF) (Italy) that has passed validate(), held in its compact form, together
 * with the static methods that validate one.
 *
 * Codice Fiscale (CF) (Italia). Sixteen upper-case characters: surname and name letters, year, a
 * month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter
 * from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one
 * of LMNPQRSTUV; it is read back before the date is checked.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate italia-codice-fiscale: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * ItaliaCodiceFiscale::validate('RSSMRA85T10A562S'); // null
 * ItaliaCodiceFiscale::parse('RSSMRA85T10A562S')->value(); // 'RSSMRA85T10A562S'
 * ```
 */
final class ItaliaCodiceFiscale implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Italian Fiscal Code (CF) (Italy). The value is first reduced to its compact()
     * form; the rules then run in order and the first one broken is returned. The errors this
     * identifier can report, in that order:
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
     * The identifier as the validator reads it: separators removed (removes spaces only); nothing
     * else is touched.
     *
     * validate() calls this first, and ItaliaCodiceFiscale stores its result. It never fails on a string:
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
     * True when $other is a ItaliaCodiceFiscale holding the same compact form.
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
        // Omocodia: when two people would get the same code, digits are replaced (from the right)
        // by these letters, L standing for 0, M for 1, ... V for 9.
        $omocodia = 'LMNPQRSTUV';
        // Month letters: A January, B February, C March, D April, E May, H June, L July,
        // M August, P September, R October, S November, T December.
        $months = 'ABCDEHLMPRST';
        // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
        // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
        // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
        // fixed by the decree that defines the code. Even positions use the plain value.
        $odd = [
            1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
        ];
        // Only digits and upper-case letters may appear (else Characters).
        if (!self::isUpperAlnum($s)) {
            return ErrorKind::Characters;
        }
        // Always sixteen characters (else Length).
        if (strlen($s) !== 16) {
            return ErrorKind::Length;
        }
        // A "numeric" position holds a digit or, after omocodia, its replacement letter.
        $numeric = static fn (string $c): bool => self::isDigits($c) || strpos($omocodia, $c) !== false;
        // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
        // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
        // A letter where a number belongs, or vice versa, is a Structure error.
        $shape = self::isUpper(substr($s, 0, 6))
            && $numeric($s[6])
            && $numeric($s[7])
            && self::isUpper($s[8])
            && $numeric($s[9])
            && $numeric($s[10])
            && self::isUpper($s[11])
            && $numeric($s[12]) && $numeric($s[13]) && $numeric($s[14])
            && self::isUpper($s[15]);
        if (!$shape) {
            return ErrorKind::Structure;
        }
        // Read a numeric position back as its digit, undoing any omocodia replacement. The
        // position is always below 10, so the fallback to 0 is never used.
        $digit = static function (string $c) use ($omocodia): int {
            $i = strpos($omocodia, $c);
            return $i !== false ? $i : ord($c) - 0x30;
        };
        // Position 9 must be one of the twelve month letters; any other letter is Date.
        $month = strpos($months, $s[8]);
        if ($month === false) {
            return ErrorKind::Date;
        }
        // Positions 10-11 are the day of birth.
        $day = $digit($s[9]) * 10 + $digit($s[10]);
        // Women have 40 added to the day (41-71); remove it to get the real day.
        if ($day > 40) {
            $day -= 40;
        }
        // The year in positions 7-8 has no century, so the month (index + 1) and day only need
        // to exist in some year, 29 February included (else Date).
        if (!self::isMonthDay($month + 1, $day)) {
            return ErrorKind::Date;
        }
        // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
        // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
        // check is computed on the characters as written, omocodia letters included.
        $sum = 0;
        for ($i = 0; $i < 15; $i++) {
            $c = ord($s[$i]);
            // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
            $value = $c <= 0x39 ? $c - 0x30 : $c - 0x41;
            $sum += $i % 2 === 0 ? $odd[$value] : $value;
        }
        // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
        return ord($s[15]) - 0x41 === $sum % 26 ? null : ErrorKind::Checksum;
    }
    private static function compactUnchecked(string $value): string
    {
        // Only spaces are removed; letters are not re-cased, so lower case is reported later.
        return str_replace(' ', '', $value);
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
}
