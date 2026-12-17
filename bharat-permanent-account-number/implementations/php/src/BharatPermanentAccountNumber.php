<?php

declare(strict_types=1);

namespace PublicProjects\BharatPermanentAccountNumber;

use JsonSerializable;
use Stringable;

/**
 * A Permanent Account Number (PAN) (India) that has passed validate(), held in its compact form,
 * together with the static methods that validate one.
 *
 * Permanent Account Number (PAN) (भारत (Bhārat)). Ten characters, AAAAA9999A: a three-letter
 * series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F
 * firm, A association of persons, T trust, B body of individuals, L local authority, J artificial
 * juridical person, G government), the first letter of the surname or name, a serial from 0001 to
 * 9999 and a check letter whose algorithm is not published.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate bharat-permanent-account-number: same rules, same
 * error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * BharatPermanentAccountNumber::validate('ABCPE1234F'); // null
 * BharatPermanentAccountNumber::parse('ABCPE1234F')->value(); // 'ABCPE1234F'
 * ```
 */
final class BharatPermanentAccountNumber implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Permanent Account Number (PAN) (India). The value is first reduced to its
     * compact() form; the rules then run in order and the first one broken is returned. The errors
     * this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     * - ErrorKind::Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
     * validate() calls this first, and BharatPermanentAccountNumber stores its result. It never fails on a string:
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
     * True when $other is a BharatPermanentAccountNumber holding the same compact form.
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
        // Only digits and upper-case letters may appear.
        if (!self::isUpperAlnum($s)) {
            return ErrorKind::Characters;
        }
        // A PAN is exactly ten characters.
        if (strlen($s) !== 10) {
            return ErrorKind::Length;
        }
        // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
        if (!(self::isUpper(substr($s, 0, 5)) && self::isDigits(substr($s, 5, 4)) && self::isUpper(substr($s, 9)))) {
            return ErrorKind::Structure;
        }
        // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
        // Either failure is Structure. The check letter is not checked.
        return str_contains('ABCFGHJLPT', $s[3]) && self::field(substr($s, 5, 4)) !== 0 ? null : ErrorKind::Structure;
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
}
