<?php

declare(strict_types=1);

namespace PublicProjects\UnitedKingdomNationalInsuranceNumber;

use JsonSerializable;
use Stringable;

/**
 * A National Insurance Number (NINO) (United Kingdom) that has passed validate(), held in its
 * compact form, together with the static methods that validate one.
 *
 * National Insurance Number (NINO) (United Kingdom). Two letters, six digits and a suffix letter A
 * to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q,
 * U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never
 * issued.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate united-kingdom-national-insurance-number: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * UnitedKingdomNationalInsuranceNumber::validate('AB 12 34 56 C'); // null
 * UnitedKingdomNationalInsuranceNumber::parse('AB 12 34 56 C')->value(); // 'AB123456C'
 * ```
 */
final class UnitedKingdomNationalInsuranceNumber implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a National Insurance Number (NINO) (United Kingdom). The value is first reduced to
     * its compact() form; the rules then run in order and the first one broken is returned. The
     * errors this identifier can report, in that order:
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
     * validate() calls this first, and UnitedKingdomNationalInsuranceNumber stores its result. It never fails on a string:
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
     * True when $other is a UnitedKingdomNationalInsuranceNumber holding the same compact form.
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
        // Only digits and upper-case letters may appear (else Characters).
        if (!self::isUpperAlnum($s)) {
            return ErrorKind::Characters;
        }
        // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
        if (strlen($s) !== 9) {
            return ErrorKind::Length;
        }
        // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
        // never used because they are easily misread.
        $firstOk = static fn (string $c): bool => self::isUpper($c) && strpos('DFIQUV', $c) === false;
        // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
        // digits. Position 9: the suffix A, B, C or D.
        $shape = $firstOk($s[0])
            && $firstOk($s[1])
            && $s[1] !== 'O'
            && self::isDigits(substr($s, 2, 6))
            && strpos('ABCD', $s[8]) !== false;
        // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
        // (the last is used for temporary numbers). A bad shape or one of these is Structure.
        if (!$shape || in_array(substr($s, 0, 2), ['BG', 'GB', 'KN', 'NK', 'NT', 'TN', 'ZZ'], true)) {
            return ErrorKind::Structure;
        }
        // There is no check digit, so the shape is all that can be verified.
        return null;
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
}
