package io.publicprojects.france_numero_d_identification_au_repertoire

/**
 * A French Social Security Number (NIR) (France) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
 * National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
 * year and month of birth, INSEE département and commune of birth, and a serial number; commonly
 * called the French social security number.
 *
 * Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `france-numero-d-identification-au-repertoire`:
 * same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38") // null
 * FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38").value // "255081416802538"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class FranceNumeroDIdentificationAuRepertoire private constructor(val value: String) : Comparable<FranceNumeroDIdentificationAuRepertoire> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is FranceNumeroDIdentificationAuRepertoire && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: FranceNumeroDIdentificationAuRepertoire): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a French Social Security Number (NIR) (France). The value is first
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
         * The identifier as the validator reads it: separators removed (also upper-cases nothing;
         * Corsica's 2A and 2B must be upper case); nothing else is touched.
         *
         * [validate] calls this first, and [FranceNumeroDIdentificationAuRepertoire] stores its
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
        fun parse(value: String): FranceNumeroDIdentificationAuRepertoire {
            validate(value)?.let { throw IdentifierException(it) }
            return FranceNumeroDIdentificationAuRepertoire(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): FranceNumeroDIdentificationAuRepertoire? = if (isValid(value)) FranceNumeroDIdentificationAuRepertoire(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
            // including lower case, or an empty string, is a CHARACTERS error.
            if (s.isEmpty()) {
                return ErrorKind.CHARACTERS
            }
            for (c in s) {
                if (!(c in '0'..'9' || c == 'A' || c == 'B')) {
                    return ErrorKind.CHARACTERS
                }
            }
            // Thirteen-character body plus a two-digit key.
            if (s.length != 15) {
                return ErrorKind.LENGTH
            }
            // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
            // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
            // may hold a letter.
            val department = s.substring(5, 7)
            // Everything before and after the department must be digits, and the department itself
            // either two digits or 2A / 2B; a letter anywhere else is a STRUCTURE error.
            if (!isDigits(s.substring(0, 5)) ||
                !(isDigits(department) || department == "2A" || department == "2B") ||
                !isDigits(s.substring(7))
            ) {
                return ErrorKind.STRUCTURE
            }
            // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
            // whole island was department 20), turning the body into a plain 13-digit number.
            val body = s.substring(0, 13).replace("2A", "19").replace("2B", "18")
            // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
            // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is CHECKSUM.
            return if ((97 - modulo(body, 97)).toLong() == number(s.substring(13))) null else ErrorKind.CHECKSUM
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

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}

/** [digits] (an all-digit string) modulo [n], digit by digit, so a long number stays exact. */
private fun modulo(digits: String, n: Int): Int {
    var r = 0
    for (c in digits) {
        r = (r * 10 + (c - '0')) % n
    }
    return r
}
