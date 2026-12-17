package io.publicprojects.sakartvelo_piradi_nomeri

/**
 * A Personal Number (Georgia) that has passed validate, held in its compact form; its companion
 * object holds the functions that validate one.
 *
 * Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a
 * check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or
 * sex, and the check-digit formula is not published, so only the length and digits can be checked.
 * The same number is a citizen's tax identification number.
 *
 * Eleven digits, the personal number: an administrative-unit code, a check digit, a
 * territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the
 * check-digit formula is not published, so only the length and the digits are checked.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `sakartvelo-piradi-nomeri`: same rules, same
 * error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * SakartveloPiradiNomeri.validate("01001012345") // null
 * SakartveloPiradiNomeri.parse("01001012345").value // "01001012345"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class SakartveloPiradiNomeri private constructor(val value: String) : Comparable<SakartveloPiradiNomeri> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is SakartveloPiradiNomeri && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: SakartveloPiradiNomeri): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Personal Number (Georgia). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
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
         * [validate] calls this first, and [SakartveloPiradiNomeri] stores its result. It never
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
        fun parse(value: String): SakartveloPiradiNomeri {
            validate(value)?.let { throw IdentifierException(it) }
            return SakartveloPiradiNomeri(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): SakartveloPiradiNomeri? = if (isValid(value)) SakartveloPiradiNomeri(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Format only: eleven digits. The check digit (position 2) is not checked because its
            // formula is not published.
            return checkDigits(s, 11)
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
