package io.publicprojects.schweiz_ahv_nummer

/**
 * A Swiss Social Security Number (AHV/AVS Number) (Switzerland) that has passed validate, held in
 * its compact form; its companion object holds the functions that validate one.
 *
 * Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It
 * is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the
 * twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV
 * card number on 1 July 2008. Used as the key for Switzerland's mandatory universal
 * health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.
 *
 * Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `schweiz-ahv-nummer`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * SchweizAhvNummer.validate("756.9217.0769.85") // null
 * SchweizAhvNummer.parse("756.9217.0769.85").value // "7569217076985"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class SchweizAhvNummer private constructor(val value: String) : Comparable<SchweizAhvNummer> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is SchweizAhvNummer && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: SchweizAhvNummer): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Swiss Social Security Number (AHV/AVS Number) (Switzerland). The value is first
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
         * [validate] calls this first, and [SchweizAhvNummer] stores its result. It never fails on
         * a string: validation, not normalization, decides whether a value is acceptable. Applying
         * it twice gives the same result as applying it once.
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
        fun parse(value: String): SchweizAhvNummer {
            validate(value)?.let { throw IdentifierException(it) }
            return SchweizAhvNummer(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): SchweizAhvNummer? = if (isValid(value)) SchweizAhvNummer(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
            checkDigits(s, 13)?.let { return it }
            // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
            // Switzerland; any other prefix is not an AHV number (STRUCTURE).
            if (!s.startsWith("756")) {
                return ErrorKind.STRUCTURE
            }
            // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
            val d = digitsOf(s)
            // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
            // ... (even index weight 1, odd index weight 3) and added up.
            var sum = 0
            for (i in 0 until 12) {
                sum += d[i] * (if (i % 2 == 0) 1 else 3)
            }
            // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
            // a mismatch with the thirteenth digit is CHECKSUM.
            return if ((10 - sum % 10) % 10 == d[12]) null else ErrorKind.CHECKSUM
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
