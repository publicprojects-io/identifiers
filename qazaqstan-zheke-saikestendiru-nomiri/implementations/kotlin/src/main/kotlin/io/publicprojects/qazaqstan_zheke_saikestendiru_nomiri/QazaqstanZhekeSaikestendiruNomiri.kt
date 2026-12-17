package io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri

/**
 * A Individual Identification Number (IIN) (Kazakhstan) that has passed validate, held in its
 * compact form; its companion object holds the functions that validate one.
 *
 * Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and
 * a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11,
 * modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is
 * 10 again the number is not issued.
 *
 * Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5
 * and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11,
 * or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `qazaqstan-zheke-saikestendiru-nomiri`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * QazaqstanZhekeSaikestendiruNomiri.validate("950101300016") // null
 * QazaqstanZhekeSaikestendiruNomiri.parse("950101300016").value // "950101300016"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class QazaqstanZhekeSaikestendiruNomiri private constructor(val value: String) : Comparable<QazaqstanZhekeSaikestendiruNomiri> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is QazaqstanZhekeSaikestendiruNomiri && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: QazaqstanZhekeSaikestendiruNomiri): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Individual Identification Number (IIN) (Kazakhstan). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
         * - [ErrorKind.DATE]: the embedded date of birth is not a real calendar date.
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
         * [validate] calls this first, and [QazaqstanZhekeSaikestendiruNomiri] stores its result.
         * It never fails on a string: validation, not normalization, decides whether a value is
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
        fun parse(value: String): QazaqstanZhekeSaikestendiruNomiri {
            validate(value)?.let { throw IdentifierException(it) }
            return QazaqstanZhekeSaikestendiruNomiri(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): QazaqstanZhekeSaikestendiruNomiri? = if (isValid(value)) QazaqstanZhekeSaikestendiruNomiri(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // An IIN is twelve digits.
            checkDigits(s, 12)?.let { return it }
            val d = digitsOf(s)
            // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
            if (d[6] < 1 || d[6] > 6) {
                return ErrorKind.STRUCTURE
            }
            // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
            val century = 1800 + (d[6] - 1) / 2 * 100
            // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
            // date, leap years included, can be checked; an impossible date is Date.
            if (!isCalendarDate(century + field(s.substring(0, 2)), field(s.substring(2, 4)), field(s.substring(4, 6)))) {
                return ErrorKind.DATE
            }
            // First pass: the first eleven digits weighted 1 to 11, modulo 11.
            var check = weightedSum(d, intArrayOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)) % 11
            // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
            // (3 to 11, then 1, 2).
            if (check == 10) {
                check = weightedSum(d, intArrayOf(3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2)) % 11
            }
            // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
            // the check. Either failure is Checksum.
            return if (check != 10 && check == d[11]) null else ErrorKind.CHECKSUM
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

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}

/** True when [year], [month] (1 to 12) and [day] name a real calendar day; the year is a full year. */
private fun isCalendarDate(year: Int, month: Int, day: Int): Boolean {
    val leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    val last = when (month) {
        1, 3, 5, 7, 8, 10, 12 -> 31
        4, 6, 9, 11 -> 30
        2 -> if (leap) 29 else 28
        else -> 0
    }
    return day in 1..last
}
