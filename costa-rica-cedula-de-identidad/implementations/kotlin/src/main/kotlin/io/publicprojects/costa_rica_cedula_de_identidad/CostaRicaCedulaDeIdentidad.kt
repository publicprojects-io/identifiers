package io.publicprojects.costa_rica_cedula_de_identidad

/**
 * A Identity Card Number (Costa Rica) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
 * digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading
 * zeroes padded. It has no check digit, so only the parts and their lengths can be checked.
 *
 * A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
 * Written with dashes, each part is checked; written as one number, nine digits (or ten with a
 * leading zero) are required. There is no check digit.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `costa-rica-cedula-de-identidad`: same rules,
 * same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * CostaRicaCedulaDeIdentidad.validate("1-0613-0584") // null
 * CostaRicaCedulaDeIdentidad.parse("1-0613-0584").value // "106130584"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class CostaRicaCedulaDeIdentidad private constructor(val value: String) : Comparable<CostaRicaCedulaDeIdentidad> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is CostaRicaCedulaDeIdentidad && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: CostaRicaCedulaDeIdentidad): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Identity Card Number (Costa Rica). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier as the validator reads it: separators removed (keeps nothing but digits;
         * the written form P-TTTT-AAAA is checked part by part); nothing else is touched.
         *
         * [validate] calls this first, and [CostaRicaCedulaDeIdentidad] stores its result. It never
         * fails on a string: validation, not normalization, decides whether a value is acceptable.
         * Applying it twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): CostaRicaCedulaDeIdentidad {
            validate(value)?.let { throw IdentifierException(it) }
            return CostaRicaCedulaDeIdentidad(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): CostaRicaCedulaDeIdentidad? = if (isValid(value)) CostaRicaCedulaDeIdentidad(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
            // (else Length).
            checkDigits(s, 9, 10)?.let { return it }
            // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
            // with 0 has no place for its extra digit, so it is a Structure error.
            var t = s
            if (t.length == 10) {
                if (!t.startsWith("0")) {
                    return ErrorKind.STRUCTURE
                }
                t = t.substring(1)
            }
            // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
            // is no check digit to apply.
            return if (t.startsWith("0")) ErrorKind.STRUCTURE else null
        }
        /**
         * True when [c] is white space as Rust's char::is_whitespace defines it (the Unicode
         * White_Space set). This differs from Char.isWhitespace: Rust also counts U+0085 and the
         * no-break spaces, and does not count U+001C to U+001F. Every such character is in the BMP.
         */
        private fun isRustWhitespace(c: Char): Boolean =
            c in '\t'..'\r' || c == ' ' || c == '\u0085' || c == '\u00a0' || c == '\u1680' ||
                c in '\u2000'..'\u200a' || c == '\u2028' || c == '\u2029' || c == '\u202f' ||
                c == '\u205f' || c == '\u3000'
        private fun compactUnchecked(value: String): String {
            // Trim white space as Rust's str::trim does (the Unicode White_Space set).
            var start = 0
            var end = value.length
            while (start < end && isRustWhitespace(value[start])) {
                start++
            }
            while (end > start && isRustWhitespace(value[end - 1])) {
                end--
            }
            // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout
            // (Kotlin's split keeps empty parts, as Rust's split does).
            val parts = value.substring(start, end).split('-')
            // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
            // at most four digits each (the leading zeros are often omitted when written).
            if (parts.size == 3 && isDigits(parts[0]) && isDigits(parts[1]) && isDigits(parts[2]) &&
                parts[0].length == 1 && parts[1].length <= 4 && parts[2].length <= 4
            ) {
                // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
                return parts[0] + parts[1].padStart(4, '0') + parts[2].padStart(4, '0')
            }
            // Any other written form: just remove separators and let validateCompact judge it.
            return stripSeparators(value)
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
private fun stripSeparators(value: String): String =
    value.filter { it != ' ' && it != '.' && it != '-' && it != '/' }

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/**
 * Every character a digit (else [ErrorKind.CHARACTERS]), and one of the allowed [lengths] (else
 * [ErrorKind.LENGTH]); null when both hold.
 */
private fun checkDigits(s: String, vararg lengths: Int): ErrorKind? = when {
    !isDigits(s) -> ErrorKind.CHARACTERS
    s.length in lengths -> null
    else -> ErrorKind.LENGTH
}
