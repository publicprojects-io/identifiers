package io.publicprojects.guatemala_codigo_unico_de_identificacion

/**
 * A Unique Identification Code (CUI) (Guatemala) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then
 * two for the department and two for the municipality of birth (RENAP). RENAP does not publish the
 * check-digit formula; open-source validators use weights 2 to 9 over the first eight digits,
 * modulo 11, but that is not confirmed by the registry.
 *
 * Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and
 * a two-digit municipality within it. RENAP does not publish the check-digit formula, so the
 * department and the municipality are checked, not the check digit.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `guatemala-codigo-unico-de-identificacion`:
 * same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * GuatemalaCodigoUnicoDeIdentificacion.validate("2643 13860 0101") // null
 * GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101").value // "2643138600101"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class GuatemalaCodigoUnicoDeIdentificacion private constructor(val value: String) : Comparable<GuatemalaCodigoUnicoDeIdentificacion> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is GuatemalaCodigoUnicoDeIdentificacion && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: GuatemalaCodigoUnicoDeIdentificacion): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Unique Identification Code (CUI) (Guatemala). The value is first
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
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [GuatemalaCodigoUnicoDeIdentificacion] stores its
         * result. It never fails on a string: validation, not normalization, decides whether a
         * value is acceptable. Applying it twice gives the same result as applying it once.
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
        fun parse(value: String): GuatemalaCodigoUnicoDeIdentificacion {
            validate(value)?.let { throw IdentifierException(it) }
            return GuatemalaCodigoUnicoDeIdentificacion(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): GuatemalaCodigoUnicoDeIdentificacion? = if (isValid(value)) GuatemalaCodigoUnicoDeIdentificacion(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        // Number of municipalities in each of the 22 departments, indexed by department code
        // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
        private val MUNICIPALITIES = intArrayOf(17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17)
        private fun validateCompact(s: String): ErrorKind? {
            // Digits only (else Characters), thirteen of them (else Length).
            checkDigits(s, 13)?.let { return it }
            // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
            // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
            val department = field(s.substring(9, 11))
            val municipality = field(s.substring(11, 13))
            // Look up the municipality count for the department; department 00 underflows and codes
            // above 22 fall off the table, both reported as Structure.
            if (department < 1 || department > MUNICIPALITIES.size) {
                return ErrorKind.STRUCTURE
            }
            val count = MUNICIPALITIES[department - 1]
            // The municipality must be 01 up to that department's count, else Structure.
            return if (municipality in 1..count) null else ErrorKind.STRUCTURE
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

/**
 * Every character a digit (else [ErrorKind.CHARACTERS]), and one of the allowed [lengths] (else
 * [ErrorKind.LENGTH]); null when both hold.
 */
private fun checkDigits(s: String, vararg lengths: Int): ErrorKind? = when {
    !isDigits(s) -> ErrorKind.CHARACTERS
    s.length in lengths -> null
    else -> ErrorKind.LENGTH
}

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}

/** The decimal value of a short all-digit field (a day, a month, a year). */
private fun field(s: String): Int = minOf(number(s), Int.MAX_VALUE.toLong()).toInt()
