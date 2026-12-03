package io.publicprojects.romania_cod_numeric_personal

/**
 * A Personal Numerical Code (CNP) (Romania) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
 * 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
 * 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
 * non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
 * check digit computed by weighted multiplication with the constant 279146358279 modulo 11
 * (remainder 10 maps to 1).
 *
 * Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and
 * a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's
 * century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a
 * foreign resident's (7, 8, 9) is not encoded.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `romania-cod-numeric-personal`: same rules,
 * same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * RomaniaCodNumericPersonal.validate("1800101221144") // null
 * RomaniaCodNumericPersonal.parse("1800101221144").value // "1800101221144"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class RomaniaCodNumericPersonal private constructor(val value: String) : Comparable<RomaniaCodNumericPersonal> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is RomaniaCodNumericPersonal && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: RomaniaCodNumericPersonal): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Personal Numerical Code (CNP) (Romania). The value is first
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
         * [validate] calls this first, and [RomaniaCodNumericPersonal] stores its result. It never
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
        fun parse(value: String): RomaniaCodNumericPersonal {
            validate(value)?.let { throw IdentifierException(it) }
            return RomaniaCodNumericPersonal(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): RomaniaCodNumericPersonal? = if (isValid(value)) RomaniaCodNumericPersonal(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
            checkDigits(s, 13)?.let { return it }
            // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
            // d[12] check digit.
            val d = digitsOf(s)
            // The first digit is 1-9; 0 is never used (STRUCTURE).
            if (d[0] == 0) {
                return ErrorKind.STRUCTURE
            }
            // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
            // Bucharest), plus 51 and 52, which were added later. Anything else is STRUCTURE.
            val county = field(s.substring(7, 9))
            if (!(county in 1..46 || county == 51 || county == 52)) {
                return ErrorKind.STRUCTURE
            }
            // Positions 4-5 are the month and 6-7 the day of birth.
            val month = field(s.substring(3, 5))
            val day = field(s.substring(5, 7))
            // The first digit gives the century for citizens: odd for men, even for women, with
            // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
            // foreigners) the century is not encoded (0 here).
            val century = when (d[0]) {
                1, 2 -> 1900
                3, 4 -> 1800
                5, 6 -> 2000
                else -> 0
            }
            // With a known century the full date (year from positions 2-3) must exist; without one
            // the month and day only need to exist in some year, 29 February included.
            val dateOk = if (century != 0) {
                isCalendarDate(century + field(s.substring(1, 3)), month, day)
            } else {
                isMonthDay(month, day)
            }
            // An impossible date is reported as DATE.
            if (!dateOk) {
                return ErrorKind.DATE
            }
            // The check uses the fixed key 279146358279 as weights over the first twelve digits,
            // modulo 11.
            val remainder = weightedSum(d, intArrayOf(2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9)) % 11
            // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
            // which must match position 13 (else CHECKSUM).
            return if ((if (remainder == 10) 1 else remainder) == d[12]) null else ErrorKind.CHECKSUM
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

/**
 * True when [month] and [day] could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known.
 */
private fun isMonthDay(month: Int, day: Int): Boolean = isCalendarDate(2000, month, day)
