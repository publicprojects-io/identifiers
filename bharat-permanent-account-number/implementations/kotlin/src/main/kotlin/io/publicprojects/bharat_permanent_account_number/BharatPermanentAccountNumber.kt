package io.publicprojects.bharat_permanent_account_number

/**
 * A Permanent Account Number (PAN) (India) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter
 * for the holder's status (P for an individual), the first letter of the surname or name, a
 * four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.
 *
 * Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
 * individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B
 * body of individuals, L local authority, J artificial juridical person, G government), the first
 * letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is
 * not published.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `bharat-permanent-account-number`: same rules,
 * same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * BharatPermanentAccountNumber.validate("ABCPE1234F") // null
 * BharatPermanentAccountNumber.parse("ABCPE1234F").value // "ABCPE1234F"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class BharatPermanentAccountNumber private constructor(val value: String) : Comparable<BharatPermanentAccountNumber> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is BharatPermanentAccountNumber && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: BharatPermanentAccountNumber): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Permanent Account Number (PAN) (India). The value is first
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
         * [validate] calls this first, and [BharatPermanentAccountNumber] stores its result. It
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
        fun parse(value: String): BharatPermanentAccountNumber {
            validate(value)?.let { throw IdentifierException(it) }
            return BharatPermanentAccountNumber(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): BharatPermanentAccountNumber? = if (isValid(value)) BharatPermanentAccountNumber(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits and upper-case letters may appear.
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // A PAN is exactly ten characters.
            if (s.length != 10) {
                return ErrorKind.LENGTH
            }
            // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
            if (!(isUpper(s.substring(0, 5)) && isDigits(s.substring(5, 9)) && isUpper(s.substring(9)))) {
                return ErrorKind.STRUCTURE
            }
            // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
            // Either failure is Structure. The check letter is not checked.
            return if ("ABCFGHJLPT".indexOf(s[3]) >= 0 && field(s.substring(5, 9)) != 0) null else ErrorKind.STRUCTURE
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

/** The decimal value of a short all-digit field (a day, a month, a year). */
private fun field(s: String): Int = minOf(number(s), Int.MAX_VALUE.toLong()).toInt()
