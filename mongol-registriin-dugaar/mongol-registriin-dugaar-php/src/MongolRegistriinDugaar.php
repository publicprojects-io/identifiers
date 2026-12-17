<?php

declare(strict_types=1);

namespace PublicProjects\MongolRegistriinDugaar;

use JsonSerializable;
use Stringable;

/**
 * A Civil Registration Number (Mongolia) that has passed validate(), held in its compact form,
 * together with the static methods that validate one.
 *
 * Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)). Two Mongolian Cyrillic
 * upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD
 * (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and
 * a control digit whose algorithm is not published.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate mongol-registriin-dugaar: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * MongolRegistriinDugaar::validate('УБ90010112'); // null
 * MongolRegistriinDugaar::parse('УБ90010112')->value(); // 'УБ90010112'
 * ```
 */
final class MongolRegistriinDugaar implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Civil Registration Number (Mongolia). The value is first reduced to its compact()
     * form; the rules then run in order and the first one broken is returned. The errors this
     * identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     * - ErrorKind::Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
     * - ErrorKind::Date: the embedded date of birth is not a real calendar date.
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
     * validate() calls this first, and MongolRegistriinDugaar stores its result. It never fails on a string:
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
     * True when $other is a MongolRegistriinDugaar holding the same compact form.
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

    /**
     * The UTF-8 characters of $s, one string per code point, as Rust's chars yields them; the
     * length of each comes from its lead byte, never running past the end of the string.
     *
     * @return list<string>
     */
    private static function utf8Chars(string $s): array
    {
        $chars = [];
        $n = strlen($s);
        $i = 0;
        while ($i < $n) {
            $b = ord($s[$i]);
            $len = $b < 0x80 ? 1 : ($b < 0xE0 ? 2 : ($b < 0xF0 ? 3 : 4));
            $chars[] = substr($s, $i, $len);
            $i += $len;
        }
        return $chars;
    }

    private static function validateCompact(string $s): ?ErrorKind
    {
        // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
        $letters = self::utf8Chars('АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ');
        $letter = static fn (string $c): bool => in_array($c, $letters, true);
        $digit = static fn (string $c): bool => strlen($c) === 1 && ord($c) >= 0x30 && ord($c) <= 0x39;
        $chars = self::utf8Chars($s);
        // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
        // fails too); anything else is Characters.
        if (count($chars) === 0) {
            return ErrorKind::Characters;
        }
        foreach ($chars as $c) {
            if (!($digit($c) || $letter($c))) {
                return ErrorKind::Characters;
            }
        }
        // Two letters and eight digits: ten characters (not bytes), else Length.
        if (count($chars) !== 10) {
            return ErrorKind::Length;
        }
        // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
        if (!($letter($chars[0]) && $letter($chars[1]))) {
            return ErrorKind::Structure;
        }
        for ($i = 2; $i < 10; $i++) {
            if (!$digit($chars[$i])) {
                return ErrorKind::Structure;
            }
        }
        // The eight digits, now ASCII, so byte positions are character positions.
        $d = implode('', array_slice($chars, 2));
        // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
        $month = self::field(substr($d, 2, 2));
        if ($month > 20) {
            $year = 2000 + self::field(substr($d, 0, 2));
            $month -= 20;
        } else {
            $year = 1900 + self::field(substr($d, 0, 2));
        }
        // The birth date must be a real day, else Date. The control digit is not checked.
        return self::isCalendarDate($year, $month, self::field(substr($d, 4, 2))) ? null : ErrorKind::Date;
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
