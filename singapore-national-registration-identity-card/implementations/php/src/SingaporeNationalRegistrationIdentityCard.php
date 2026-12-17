<?php

declare(strict_types=1);

namespace PublicProjects\SingaporeNationalRegistrationIdentityCard;

use JsonSerializable;
use Stringable;

/**
 * A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
 * (Singapore) that has passed validate(), held in its compact form, together with the static
 * methods that validate one.
 *
 * National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
 * (Singapore). A prefix letter (S or T for citizens and permanent residents, F or G for
 * foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G)
 * modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate singapore-national-registration-identity-card:
 * same rules, same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * SingaporeNationalRegistrationIdentityCard::validate('S1234567D'); // null
 * SingaporeNationalRegistrationIdentityCard::parse('S1234567D')->value(); // 'S1234567D'
 * ```
 */
final class SingaporeNationalRegistrationIdentityCard implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number
     * (FIN) (Singapore). The value is first reduced to its compact() form; the rules then run in
     * order and the first one broken is returned. The errors this identifier can report, in that
     * order:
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
     * validate() calls this first, and SingaporeNationalRegistrationIdentityCard stores its result. It never fails on a string:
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
     * True when $other is a SingaporeNationalRegistrationIdentityCard holding the same compact form.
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
        // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
        if (!self::isUpperAlnum($s)) {
            return ErrorKind::Characters;
        }
        // Prefix letter, seven digits and check letter: nine characters.
        if (strlen($s) !== 9) {
            return ErrorKind::Length;
        }
        // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
        // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
        // position 9 is a letter. Characters in the wrong places are Structure.
        if (!in_array($s[0], ['S', 'T', 'F', 'G'], true) || !self::isDigits(substr($s, 1, 7)) || !self::isUpper($s[8])) {
            return ErrorKind::Structure;
        }
        // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
        // from the 1900s series (S and F) for the same seven digits.
        $offset = $s[0] === 'T' || $s[0] === 'G' ? 4 : 0;
        // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
        $sum = self::weightedSum(self::digitsOf(substr($s, 1, 7)), [2, 7, 6, 5, 4, 3, 2]) + $offset;
        // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
        // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
        $table = $s[0] === 'S' || $s[0] === 'T' ? 'JZIHGFEDCBA' : 'XWUTRQPNMLK';
        // The looked-up letter must equal the ninth character, else Checksum.
        return $table[$sum % 11] === $s[8] ? null : ErrorKind::Checksum;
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
