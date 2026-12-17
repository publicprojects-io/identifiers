package io.publicprojects.belgique_numero_de_registre_national

/**
 * A National Register Number (NRN) (Belgium) that has passed validate, held in its compact form;
 * its companion object holds the functions that validate one.
 *
 * Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
 * ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.
 *
 * Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
 * equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
 * 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for
 * an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never
 * issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `belgique-numero-de-registre-national`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28") // null
 * BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28").value // "85073003328"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class BelgiqueNumeroDeRegistreNational private constructor(val value: String) : Comparable<BelgiqueNumeroDeRegistreNational> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is BelgiqueNumeroDeRegistreNational && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: BelgiqueNumeroDeRegistreNational): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a National Register Number (NRN) (Belgium). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.DATE]: the embedded date of birth is not a real calendar date.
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
         * [validate] calls this first, and [BelgiqueNumeroDeRegistreNational] stores its result. It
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
        fun parse(value: String): BelgiqueNumeroDeRegistreNational {
            validate(value)?.let { throw IdentifierException(it) }
            return BelgiqueNumeroDeRegistreNational(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): BelgiqueNumeroDeRegistreNational? = if (isValid(value)) BelgiqueNumeroDeRegistreNational(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
            checkDigits(s, 11)?.let { return it }
            // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
            val month = field(s.substring(2, 4))
            val day = field(s.substring(4, 6))
            // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
            // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
            // month, giving 20-32 or 40-52. Any other month value is a DATE error.
            if (month > 12 && month !in 20..32 && month !in 40..52) {
                return ErrorKind.DATE
            }
            // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
            // against a calendar because of these placeholder values.
            if (day > 31) {
                return ErrorKind.DATE
            }
            // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
            // which is a STRUCTURE error rather than a date or checksum problem.
            if (field(s.substring(6, 9)) == 0) {
                return ErrorKind.STRUCTURE
            }
            // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
            val check = number(s.substring(9))
            val base = number(s.substring(0, 9))
            // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
            // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
            // number is valid if either form matches; neither matching is a CHECKSUM error.
            if (check == expectedCheck(base) || check == expectedCheck(2_000_000_000L + base)) {
                return null
            }
            return ErrorKind.CHECKSUM
        }
        /** The check is 97 minus the protected number modulo 97, so it runs from 01 to 97. */
        private fun expectedCheck(n: Long): Long = 97 - (n % 97)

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
