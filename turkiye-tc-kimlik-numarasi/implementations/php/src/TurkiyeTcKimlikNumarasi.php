<?php

declare(strict_types=1);

namespace PublicProjects\TurkiyeTcKimlikNumarasi;

use JsonSerializable;
use Stringable;

/**
 * A Turkish Republic Identity Number (Turkey) that has passed validate(), held in its compact form,
 * together with the static methods that validate one.
 *
 * T.C. Kimlik Numarası (Türkiye). Eleven digits, the first not 0. The tenth digit is ((sum of
 * digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the
 * sum of the first ten modulo 10.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate turkiye-tc-kimlik-numarasi: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * TurkiyeTcKimlikNumarasi::validate('10000000146'); // null
 * TurkiyeTcKimlikNumarasi::parse('10000000146')->value(); // '10000000146'
 * ```
 */
final class TurkiyeTcKimlikNumarasi implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Turkish Republic Identity Number (Turkey). The value is first reduced to its
     * compact() form; the rules then run in order and the first one broken is returned. The errors
     * this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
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
     * validate() calls this first, and TurkiyeTcKimlikNumarasi stores its result. It never fails on a string:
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
     * True when $other is a TurkiyeTcKimlikNumarasi holding the same compact form.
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
        // Numbers are never issued with a leading zero (Structure).
        if ($s[0] === '0') {
            return ErrorKind::Structure;
        }
        // Signed digit values, because the first check subtracts and can go negative.
        $d = self::digitsOf($s);
        // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
        $odd = $d[0] + $d[2] + $d[4] + $d[6] + $d[8];
        // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
        $even = $d[1] + $d[3] + $d[5] + $d[7];
        // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
        // rem_euclid keeps the result in 0..10 even when the difference is negative.
        if (((($odd * 7 - $even) % 10) + 10) % 10 !== $d[9]) {
            return ErrorKind::Checksum;
        }
        // Second check digit (position 11): the last digit of the sum of the first ten digits.
        $sum = 0;
        for ($i = 0; $i < 10; $i++) {
            $sum += $d[$i];
        }
        return $sum % 10 === $d[10] ? null : ErrorKind::Checksum;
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
     * The value of each byte of an all-digit string (any other byte wraps as Rust's u8 does).
     *
     * @return list<int>
     */
    private static function digitsOf(string $s): array
    {
        $digits = [];
        $n = strlen($s);
        for ($i = 0; $i < $n; $i++) {
            $digits[] = (ord($s[$i]) - 0x30) & 0xFF;
        }
        return $digits;
    }
}
