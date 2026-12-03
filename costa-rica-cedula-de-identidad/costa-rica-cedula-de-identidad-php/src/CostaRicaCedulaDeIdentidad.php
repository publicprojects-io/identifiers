<?php

declare(strict_types=1);

namespace PublicProjects\CostaRicaCedulaDeIdentidad;

use JsonSerializable;
use Stringable;

/**
 * A Identity Card Number (Costa Rica) that has passed validate(), held in its compact form,
 * together with the static methods that validate one.
 *
 * Cédula de Identidad (Cédula de Persona Física) (Costa Rica). A province digit (1 to 9), a volume
 * (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is
 * checked; written as one number, nine digits (or ten with a leading zero) are required. There is
 * no check digit.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate costa-rica-cedula-de-identidad: same rules, same
 * error kinds, same worked examples. The contract is in spec/index.md.
 *
 * ```php
 * CostaRicaCedulaDeIdentidad::validate('1-0613-0584'); // null
 * CostaRicaCedulaDeIdentidad::parse('1-0613-0584')->value(); // '106130584'
 * ```
 */
final class CostaRicaCedulaDeIdentidad implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Identity Card Number (Costa Rica). The value is first reduced to its compact()
     * form; the rules then run in order and the first one broken is returned. The errors this
     * identifier can report, in that order:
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
     * The identifier as the validator reads it: separators removed (keeps nothing but digits; the
     * written form P-TTTT-AAAA is checked part by part); nothing else is touched.
     *
     * validate() calls this first, and CostaRicaCedulaDeIdentidad stores its result. It never fails on a string:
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
     * True when $other is a CostaRicaCedulaDeIdentidad holding the same compact form.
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
        // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
        // (else Length).
        $e = self::checkDigits($s, [9, 10]);
        if ($e !== null) {
            return $e;
        }
        // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
        // with 0 has no place for its extra digit, so it is a Structure error.
        if (strlen($s) === 10) {
            if ($s[0] !== '0') {
                return ErrorKind::Structure;
            }
            $s = substr($s, 1);
        }
        // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
        // is no check digit to apply.
        return $s[0] === '0' ? ErrorKind::Structure : null;
    }

    /**
     * Reads the dashed form P-TTTT-AAAA part by part, zero-padding the volume and entry; any other
     * form only loses its separators.
     */
    private static function compactUnchecked(string $value): string
    {
        // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
        $parts = explode('-', self::trimWhiteSpace($value));
        // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
        // at most four digits each (the leading zeros are often omitted when written).
        if (count($parts) === 3 && self::isDigits($parts[0]) && self::isDigits($parts[1]) && self::isDigits($parts[2])
            && strlen($parts[0]) === 1 && strlen($parts[1]) <= 4 && strlen($parts[2]) <= 4) {
            // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
            return $parts[0] . str_pad($parts[1], 4, '0', STR_PAD_LEFT) . str_pad($parts[2], 4, '0', STR_PAD_LEFT);
        }
        // Any other written form: just remove separators and let validateCompact judge it.
        return self::stripSeparators($value);
    }

    /**
     * The value without leading and trailing white space, as Rust's str trim removes it: the
     * Unicode White_Space set, matched as whole UTF-8 sequences.
     */
    private static function trimWhiteSpace(string $value): string
    {
        $spaces = [
            "\t", "\n", "\u{b}", "\u{c}", "\r", ' ', "\u{85}", "\u{a0}", "\u{1680}",
            "\u{2000}", "\u{2001}", "\u{2002}", "\u{2003}", "\u{2004}", "\u{2005}", "\u{2006}",
            "\u{2007}", "\u{2008}", "\u{2009}", "\u{200a}", "\u{2028}", "\u{2029}", "\u{202f}",
            "\u{205f}", "\u{3000}",
        ];
        // Remove one white-space character at a time from the front, then from the back.
        do {
            $before = $value;
            foreach ($spaces as $space) {
                if (str_starts_with($value, $space)) {
                    $value = substr($value, strlen($space));
                }
            }
        } while ($value !== $before);
        do {
            $before = $value;
            foreach ($spaces as $space) {
                if (str_ends_with($value, $space)) {
                    $value = substr($value, 0, -strlen($space));
                }
            }
        } while ($value !== $before);
        return $value;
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
}
