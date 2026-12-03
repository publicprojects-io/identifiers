package io.publicprojects.peru_documento_nacional_de_identidad

/**
 * A National Identity Document (DNI) (Peru) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
 * character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
 * the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
 * "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.
 *
 * Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
 * sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
 * of `KJIHGFEDCBA`; either is accepted.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `peru-documento-nacional-de-identidad`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * PeruDocumentoNacionalDeIdentidad.validate("10117410-2") // null
 * PeruDocumentoNacionalDeIdentidad.parse("10117410-2").value // "101174102"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class PeruDocumentoNacionalDeIdentidad private constructor(val value: String) : Comparable<PeruDocumentoNacionalDeIdentidad> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is PeruDocumentoNacionalDeIdentidad && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: PeruDocumentoNacionalDeIdentidad): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a National Identity Document (DNI) (Peru). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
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
         * [validate] calls this first, and [PeruDocumentoNacionalDeIdentidad] stores its result. It
         * never fails on a string: validation, not normalization, decides whether a value is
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
        fun parse(value: String): PeruDocumentoNacionalDeIdentidad {
            validate(value)?.let { throw IdentifierException(it) }
            return PeruDocumentoNacionalDeIdentidad(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): PeruDocumentoNacionalDeIdentidad? = if (isValid(value)) PeruDocumentoNacionalDeIdentidad(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits and upper-case letters may appear (the check character can be a letter).
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // Eight digits alone, or eight digits plus the check character.
            if (s.length != 8 && s.length != 9) {
                return ErrorKind.LENGTH
            }
            // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
            // Characters because the number part allows only digits.
            if (!isDigits(s.substring(0, 8))) {
                return ErrorKind.CHARACTERS
            }
            // Without the optional check character there is nothing more to verify.
            if (s.length == 8) {
                return null
            }
            // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
            // the two equivalent check tables below.
            val r = weightedSum(digitsOf(s.substring(0, 8)), intArrayOf(3, 2, 7, 6, 5, 4, 3, 2)) % 11
            val check = s[8]
            // The check may be printed as a digit (table 65432110987) or as a letter (table
            // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
            if ("65432110987"[r] == check || "KJIHGFEDCBA"[r] == check) {
                return null
            }
            return ErrorKind.CHECKSUM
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

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}
