package io.publicprojects.qatar_al_raqm_al_shakhsi

/**
 * A Qatar ID Number (QID) (Qatar) that has passed validate, held in its compact form; its companion
 * object holds the functions that validate one.
 *
 * Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the
 * 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial.
 * No check digit is published.
 *
 * Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the
 * 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial.
 * No check digit is published.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `qatar-al-raqm-al-shakhsi`: same rules, same
 * error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * QatarAlRaqmAlShakhsi.validate("28563412345") // null
 * QatarAlRaqmAlShakhsi.parse("28563412345").value // "28563412345"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class QatarAlRaqmAlShakhsi private constructor(val value: String) : Comparable<QatarAlRaqmAlShakhsi> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is QatarAlRaqmAlShakhsi && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: QatarAlRaqmAlShakhsi): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Qatar ID Number (QID) (Qatar). The value is first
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
         * [validate] calls this first, and [QatarAlRaqmAlShakhsi] stores its result. It never fails
         * on a string: validation, not normalization, decides whether a value is acceptable.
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
        fun parse(value: String): QatarAlRaqmAlShakhsi {
            validate(value)?.let { throw IdentifierException(it) }
            return QatarAlRaqmAlShakhsi(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): QatarAlRaqmAlShakhsi? = if (isValid(value)) QatarAlRaqmAlShakhsi(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // A QID is eleven digits.
            checkDigits(s, 11)?.let { return it }
            // The first digit is the century of birth: 2 or 3; anything else is Structure.
            return if (s[0] == '2' || s[0] == '3') null else ErrorKind.STRUCTURE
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
