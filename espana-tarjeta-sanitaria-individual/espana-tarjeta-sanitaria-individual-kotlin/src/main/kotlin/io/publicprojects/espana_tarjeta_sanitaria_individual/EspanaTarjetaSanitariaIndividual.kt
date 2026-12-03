package io.publicprojects.espana_tarjeta_sanitaria_individual

/**
 * A Individual Health Card (TSI) (Spain) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Individual health card issued by the autonomous regional health administrations and INGESA,
 * linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de
 * Salud) and valid throughout Spain's National Health System.
 *
 * Upper-case letters and digits. Each regional health service issues its own layout (the national
 * CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is
 * published, so only the characters and a length of 8 to 16 are checked.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `espana-tarjeta-sanitaria-individual`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * EspanaTarjetaSanitariaIndividual.validate("BBBB12345678") // null
 * EspanaTarjetaSanitariaIndividual.parse("BBBB12345678").value // "BBBB12345678"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class EspanaTarjetaSanitariaIndividual private constructor(val value: String) : Comparable<EspanaTarjetaSanitariaIndividual> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is EspanaTarjetaSanitariaIndividual && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: EspanaTarjetaSanitariaIndividual): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Individual Health Card (TSI) (Spain). The value is first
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
         * [validate] calls this first, and [EspanaTarjetaSanitariaIndividual] stores its result. It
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
        fun parse(value: String): EspanaTarjetaSanitariaIndividual {
            validate(value)?.let { throw IdentifierException(it) }
            return EspanaTarjetaSanitariaIndividual(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): EspanaTarjetaSanitariaIndividual? = if (isValid(value)) EspanaTarjetaSanitariaIndividual(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Regional layouts differ, so only the character set is common: digits and upper-case
            // letters, else a Characters error.
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
            // digit is applied because no common one is published.
            return if (s.length in 8..16) null else ErrorKind.LENGTH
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

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }
