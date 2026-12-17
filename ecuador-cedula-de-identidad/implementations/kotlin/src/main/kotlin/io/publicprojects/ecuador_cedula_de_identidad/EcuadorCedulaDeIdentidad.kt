package io.publicprojects.ecuador_cedula_de_identidad

/**
 * A Identity Card Number (Ecuador) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
 * below 6 for a natural person, six more digits, and a check digit. The first nine digits are
 * multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
 * the check digit brings the sum to the next multiple of 10.
 *
 * Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2
 * 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `ecuador-cedula-de-identidad`: same rules, same
 * error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * EcuadorCedulaDeIdentidad.validate("1710034065") // null
 * EcuadorCedulaDeIdentidad.parse("1710034065").value // "1710034065"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class EcuadorCedulaDeIdentidad private constructor(val value: String) : Comparable<EcuadorCedulaDeIdentidad> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is EcuadorCedulaDeIdentidad && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: EcuadorCedulaDeIdentidad): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Identity Card Number (Ecuador). The value is first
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
         * [validate] calls this first, and [EcuadorCedulaDeIdentidad] stores its result. It never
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
        fun parse(value: String): EcuadorCedulaDeIdentidad {
            validate(value)?.let { throw IdentifierException(it) }
            return EcuadorCedulaDeIdentidad(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): EcuadorCedulaDeIdentidad? = if (isValid(value)) EcuadorCedulaDeIdentidad(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // A cédula is exactly ten digits.
            checkDigits(s, 10)?.let { return it }
            val d = digitsOf(s)
            // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
            // Ecuadorians registered abroad.
            val province = field(s.substring(0, 2))
            // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
            // the RUC numbering). A bad province or third digit is reported as Structure.
            if (!(province in 1..24 || province == 30) || d[2] > 5) {
                return ErrorKind.STRUCTURE
            }
            // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
            // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
            var sum = 0
            for (i in 0 until 9) {
                // Even positions (first, third, ...) are doubled; odd positions are kept.
                val product = d[i] * (if (i % 2 == 0) 2 else 1)
                // Reduce a product of 10 to 18 to its digit sum.
                sum += if (product > 9) product - 9 else product
            }
            // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
            return if ((10 - sum % 10) % 10 == d[9]) null else ErrorKind.CHECKSUM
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

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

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
