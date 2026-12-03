<?php

declare(strict_types=1);

namespace PublicProjects\HongKongIdentityCard;

use JsonSerializable;
use Stringable;

/**
 * A Hong Kong Identity Card Number (Hong Kong) that has passed validate(), held in its compact
 * form, together with the static methods that validate one.
 *
 * 香港身份證號碼 (香港 (Hēunggóng)). One or two letters, six digits and a check digit or A. Each letter is
 * 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check
 * is 11 minus the sum modulo 11 (10 is A, 11 is 0).
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate hong-kong-identity-card: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * HongKongIdentityCard::validate('A123456(3)'); // null
 * HongKongIdentityCard::parse('A123456(3)')->value(); // 'A1234563'
 * ```
 */
final class HongKongIdentityCard implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Hong Kong Identity Card Number (Hong Kong). The value is first reduced to its
     * compact() form; the rules then run in order and the first one broken is returned. The errors
     * this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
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
     * The identifier as the validator reads it: separators removed (also removes the brackets
     * around the check digit); nothing else is touched.
     *
     * validate() calls this first, and HongKongIdentityCard stores its result. It never fails on a string:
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
     * True when $other is a HongKongIdentityCard holding the same compact form.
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
        // Only upper-case letters and digits remain once separators and brackets are removed.
        if (!self::isUpperAlnum($s)) {
            return ErrorKind::Characters;
        }
        $n = strlen($s);
        // The number of leading letters: one for most cards, two for some later series.
        $letters = 0;
        while ($letters < $n && self::isUpper($s[$letters])) {
            $letters++;
        }
        // The layout: one or two letters, then six digits, then the check character (a digit or
        // A for the value 10), so the total length is the letter count plus seven.
        $shape = $letters >= 1 && $letters <= 2
            && $n === $letters + 7
            && self::isDigits(substr($s, $letters, 6))
            && (self::isDigits($s[$n - 1]) || $s[$n - 1] === 'A');
        // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
        if (!$shape) {
            return $n >= 8 && $n <= 9 ? ErrorKind::Structure : ErrorKind::Length;
        }
        // Letter values: A is 10 through Z at 35.
        // The checksum always uses two letter slots. With one letter the empty first slot counts
        // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
        // letter.
        $values = [$letters === 1 ? 36 : ord($s[0]) - 0x41 + 10, ord($s[$letters - 1]) - 0x41 + 10];
        // Then the six digits, giving eight values in all.
        $values = array_merge($values, self::digitsOf(substr($s, $letters, 6)));
        // The eight values are weighted 9 down to 2 from the left.
        $sum = self::weightedSum($values, [9, 8, 7, 6, 5, 4, 3, 2]);
        // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
        // 1 to 9 are written as that digit.
        $value = 11 - $sum % 11;
        $expected = match ($value) {
            11 => '0',
            10 => 'A',
            default => chr(0x30 + $value),
        };
        // The computed character must equal the last character, else Checksum.
        return $expected === $s[$n - 1] ? null : ErrorKind::Checksum;
    }

    private static function compactUnchecked(string $value): string
    {
        // Remove the usual separators, then the brackets printed around the check digit, so
        // "A123456(3)" becomes "A1234563".
        return str_replace(['(', ')'], '', self::stripSeparators($value));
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

    /**
     * The sum of each digit times its weight, over as many digits as there are weights.
     *
     * @param list<int> $digits
     * @param list<int> $weights
     */
    private static function weightedSum(array $digits, array $weights): int
    {
        $sum = 0;
        $n = min(count($digits), count($weights));
        for ($i = 0; $i < $n; $i++) {
            $sum += $digits[$i] * $weights[$i];
        }
        return $sum;
    }
}
