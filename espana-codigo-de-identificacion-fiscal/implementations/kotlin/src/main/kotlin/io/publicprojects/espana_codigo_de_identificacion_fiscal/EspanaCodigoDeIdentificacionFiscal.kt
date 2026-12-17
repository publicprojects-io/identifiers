package io.publicprojects.espana_codigo_de_identificacion_fiscal

/**
 * A Tax Identification Number (Spain) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used).
 * Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE
 * (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF
 * designates natural persons.
 *
 * Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so
 * the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have
 * other shapes and are not covered.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `espana-codigo-de-identificacion-fiscal`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * EspanaCodigoDeIdentificacionFiscal.validate("12345678Z") // null
 * EspanaCodigoDeIdentificacionFiscal.parse("12345678Z").value // "12345678Z"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class EspanaCodigoDeIdentificacionFiscal private constructor(val value: String) : Comparable<EspanaCodigoDeIdentificacionFiscal> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is EspanaCodigoDeIdentificacionFiscal && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: EspanaCodigoDeIdentificacionFiscal): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Tax Identification Number (Spain). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
         * - [ErrorKind.CHECKSUM]: the check digit or check letter does not match the rest of the
         *   number, which usually means a typing mistake.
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
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [EspanaCodigoDeIdentificacionFiscal] stores its result.
         * It never fails on a string: validation, not normalization, decides whether a value is
         * acceptable. Applying it twice gives the same result as applying it once.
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
        fun parse(value: String): EspanaCodigoDeIdentificacionFiscal {
            validate(value)?.let { throw IdentifierException(it) }
            return EspanaCodigoDeIdentificacionFiscal(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): EspanaCodigoDeIdentificacionFiscal? = if (isValid(value)) EspanaCodigoDeIdentificacionFiscal(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits and upper-case letters may appear (else CHARACTERS).
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // Eight digits plus one letter: nine characters (else LENGTH).
            if (s.length != 9) {
                return ErrorKind.LENGTH
            }
            // Positions 1-8 must be digits and position 9 a letter (else STRUCTURE).
            if (!isDigits(s.substring(0, 8)) || !isUpper(s.substring(8, 9))) {
                return ErrorKind.STRUCTURE
            }
            // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
            // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
            val table = "TRWAGMYFPDXBNJZSQVHLCKE"
            // The eight-digit number modulo 23 picks the letter (always below 23).
            val index = (number(s.substring(0, 8)) % 23).toInt()
            // Position 9 must be that letter; otherwise CHECKSUM.
            return if (table[index] == s[8]) null else ErrorKind.CHECKSUM
        }

        /** Separators removed; see [compact]. */
        private fun compactUnchecked(value: String): String = stripSeparators(value)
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

/** True when [s] is non-empty and every character is an ASCII upper-case letter. */
private fun isUpper(s: String): Boolean = s.isNotEmpty() && s.all { it in 'A'..'Z' }

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}
