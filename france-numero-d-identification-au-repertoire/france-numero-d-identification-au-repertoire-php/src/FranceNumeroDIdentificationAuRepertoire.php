<?php

declare(strict_types=1);

namespace PublicProjects\FranceNumeroDIdentificationAuRepertoire;

use JsonSerializable;
use Stringable;

/**
 * A French Social Security Number (NIR) (France) that has passed validate(), held in its compact
 * form, together with the static methods that validate one.
 *
 * Numéro d'Identification au Répertoire (NIR) (France). Fifteen characters: a thirteen-character
 * body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B)
 * and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate france-numero-d-identification-au-repertoire: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * FranceNumeroDIdentificationAuRepertoire::validate('2 55 08 14 168 025 38'); // null
 * FranceNumeroDIdentificationAuRepertoire::parse('2 55 08 14 168 025 38')->value(); // '255081416802538'
 * ```
 */
final class FranceNumeroDIdentificationAuRepertoire implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a French Social Security Number (NIR) (France). The value is first reduced to its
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
     * The identifier as the validator reads it: separators removed (also upper-cases nothing;
     * Corsica's 2A and 2B must be upper case); nothing else is touched.
     *
     * validate() calls this first, and FranceNumeroDIdentificationAuRepertoire stores its result. It never fails on a string:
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
     * True when $other is a FranceNumeroDIdentificationAuRepertoire holding the same compact form.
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
        // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
        // including lower case, or an empty string, is a Characters error.
        $n = strlen($s);
        if ($n === 0) {
            return ErrorKind::Characters;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if (!(($b >= 0x30 && $b <= 0x39) || $b === 0x41 || $b === 0x42)) {
                return ErrorKind::Characters;
            }
        }
        // Thirteen-character body plus a two-digit key.
        if ($n !== 15) {
            return ErrorKind::Length;
        }
        // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
        // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
        // may hold a letter.
        $department = substr($s, 5, 2);
        // Everything before and after the department must be digits, and the department itself
        // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
        if (
            !self::isDigits(substr($s, 0, 5))
            || !(self::isDigits($department) || $department === '2A' || $department === '2B')
            || !self::isDigits(substr($s, 7))
        ) {
            return ErrorKind::Structure;
        }
        // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
        // whole island was department 20), turning the body into a plain 13-digit number.
        $body = str_replace('2B', '18', str_replace('2A', '19', substr($s, 0, 13)));
        // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
        // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
        if (97 - self::modulo($body, 97) === self::number(substr($s, 13))) {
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
     * $digits (an all-digit string) modulo $n, digit by digit, so a long number stays exact.
     */
    private static function modulo(string $digits, int $n): int
    {
        $r = 0;
        $len = strlen($digits);
        for ($i = 0; $i < $len; $i++) {
            $r = ($r * 10 + ((ord($digits[$i]) - 0x30) & 0xFF)) % $n;
        }
        return $r;
    }
}
