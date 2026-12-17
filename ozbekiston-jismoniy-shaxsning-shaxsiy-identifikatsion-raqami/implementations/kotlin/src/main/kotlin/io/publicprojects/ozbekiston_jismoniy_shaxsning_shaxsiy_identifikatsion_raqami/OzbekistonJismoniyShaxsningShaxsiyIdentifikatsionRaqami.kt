package io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami

/**
 * A Personal Identification Number of an Individual (PINFL) (Uzbekistan) that has passed validate,
 * held in its compact form; its companion object holds the functions that validate one.
 *
 * Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit
 * from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing
 * district, a three-digit sequence and a final check digit. The check-digit formula is not
 * published, so check the length, the digits and the first digit's range.
 *
 * Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth,
 * the issuing district, a sequence and a check digit. The check-digit formula is not published, so
 * the length, the digits and the first digit's range are checked.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate
 * `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`: same rules, same error kinds,
 * same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("31234567890123") // null
 * OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123").value // "31234567890123"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami private constructor(val value: String) : Comparable<OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Personal Identification Number of an Individual (PINFL) (Uzbekistan). The value is first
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
         * [validate] calls this first, and
         * [OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami] stores its result. It never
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
        fun parse(value: String): OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami {
            validate(value)?.let { throw IdentifierException(it) }
            return OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami? = if (isValid(value)) OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Digits only (else Characters), fourteen of them (else Length).
            checkDigits(s, 14)?.let { return it }
            // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
            // other values are a Structure error. No check digit is applied because none is published.
            return if (s[0] in '1'..'6') null else ErrorKind.STRUCTURE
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
