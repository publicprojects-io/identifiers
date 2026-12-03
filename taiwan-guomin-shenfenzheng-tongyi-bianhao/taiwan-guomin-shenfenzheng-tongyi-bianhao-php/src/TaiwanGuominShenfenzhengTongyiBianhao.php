<?php

declare(strict_types=1);

namespace PublicProjects\TaiwanGuominShenfenzhengTongyiBianhao;

use JsonSerializable;
use Stringable;

/**
 * A National Identification Card Number (Taiwan) that has passed validate(), held in its compact
 * form, together with the static methods that validate one.
 *
 * 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)). A letter for the issuing office, a
 * digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10
 * ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1
 * must sum to a multiple of 10.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate taiwan-guomin-shenfenzheng-tongyi-bianhao: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * TaiwanGuominShenfenzhengTongyiBianhao::validate('A123456789'); // null
 * TaiwanGuominShenfenzhengTongyiBianhao::parse('A123456789')->value(); // 'A123456789'
 * ```
 */
final class TaiwanGuominShenfenzhengTongyiBianhao implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a National Identification Card Number (Taiwan). The value is first reduced to its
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
     * validate() calls this first, and TaiwanGuominShenfenzhengTongyiBianhao stores its result. It never fails on a string:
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
     * True when $other is a TaiwanGuominShenfenzhengTongyiBianhao holding the same compact form.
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
        // Only upper-case letters and digits occur; anything else is Characters.
        if (!self::isUpperAlnum($s)) {
            return ErrorKind::Characters;
        }
        // One letter and nine digits: ten characters.
        if (strlen($s) !== 10) {
            return ErrorKind::Length;
        }
        // Position 1 is the letter of the city or county of first registration. Position 2 is the
        // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
        // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
        if (!self::isUpper($s[0]) || !in_array($s[1], ['1', '2', '8', '9'], true) || !self::isDigits(substr($s, 1))) {
            return ErrorKind::Structure;
        }
        // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
        // and sit out of alphabetical order, I=34 and O=35).
        $letters = 'ABCDEFGHJKLMNPQRSTUVXYWZIO';
        // The two-digit code for the first letter (its index in that order plus 10).
        $position = strpos($letters, $s[0]);
        $code = ($position === false ? 0 : $position) + 10;
        // The nine digits after the letter: sex digit, seven serial digits, check digit.
        $d = self::digitsOf(substr($s, 1));
        // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
        // eight digits, and 1 to the check digit d[8].
        $sum = intdiv($code, 10) + $code % 10 * 9 + self::weightedSum($d, [8, 7, 6, 5, 4, 3, 2, 1]) + $d[8];
        // The total must be a multiple of 10, else Checksum.
        return $sum % 10 === 0 ? null : ErrorKind::Checksum;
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
