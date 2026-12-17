package io.publicprojects.norge_fodselsnummer

/**
 * A Birth Number / 11-digit Personal ID (Norway) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a
 * personal/serial number — odd for males, even for females. The final two digits are check digits
 * computed using a weighted Modulus-11.
 *
 * Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3
 * 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10
 * is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first
 * digit of the month. The century comes from the individual number and the year.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `norge-fodselsnummer`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * NorgeFodselsnummer.validate("01010750160") // null
 * NorgeFodselsnummer.parse("01010750160").value // "01010750160"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class NorgeFodselsnummer private constructor(val value: String) : Comparable<NorgeFodselsnummer> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is NorgeFodselsnummer && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: NorgeFodselsnummer): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Birth Number / 11-digit Personal ID (Norway). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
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
         * [validate] calls this first, and [NorgeFodselsnummer] stores its result. It never fails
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
        fun parse(value: String): NorgeFodselsnummer {
            validate(value)?.let { throw IdentifierException(it) }
            return NorgeFodselsnummer(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): NorgeFodselsnummer? = if (isValid(value)) NorgeFodselsnummer(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
            checkDigits(s, 11)?.let { return it }
            // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
            val d = digitsOf(s)
            // Positions 1-2 are the day and 3-4 the month of birth.
            var day = field(s.substring(0, 2))
            var month = field(s.substring(2, 4))
            // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
            // to the day; remove it to get the real day.
            if (day > 40) {
                day -= 40
            }
            // An H-number (a temporary health-care number) adds 40 to the month in the same way.
            if (month > 40) {
                month -= 40
            }
            // Positions 5-6 are the year within the century.
            val yy = field(s.substring(4, 6))
            // Positions 7-9 are the individual number; its range, together with the year, fixes the
            // century of birth.
            val serial = field(s.substring(6, 9))
            // Allocation rules:
            //   000-499 -> 1900-1999
            //   500-749 with year 54-99 -> 1854-1899
            //   900-999 with year 40-99 -> 1940-1999
            //   500-999 with year 00-39 -> 2000-2039
            // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
            // birth year cannot be determined and the number is reported as DATE.
            val century = when {
                serial < 500 -> 1900
                serial < 750 && yy >= 54 -> 1800
                serial >= 900 && yy >= 40 -> 1900
                yy < 40 -> 2000
                else -> return ErrorKind.DATE
            }
            // The resulting full date must exist, leap years included (else DATE).
            if (!isCalendarDate(century + yy, month, day)) {
                return ErrorKind.DATE
            }
            // The first check digit (position 10) covers the nine date and individual digits.
            val k1 = modulus11Check(d, intArrayOf(3, 7, 6, 1, 8, 9, 4, 5, 2))
            // The second check digit (position 11) covers those nine plus the first check digit.
            val k2 = modulus11Check(d, intArrayOf(5, 4, 3, 2, 7, 6, 5, 4, 3, 2))
            // Both must match their positions, and neither may be 10, because individual numbers
            // that would produce a two-digit check are skipped when numbers are issued (CHECKSUM).
            if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10) {
                return null
            }
            return ErrorKind.CHECKSUM
        }
        /**
         * Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is written as
         * 0. A result of 10 is kept as 10 so it can be rejected by the caller.
         */
        private fun modulus11Check(d: IntArray, weights: IntArray): Int {
            val n = 11 - weightedSum(d, weights) % 11
            return if (n == 11) 0 else n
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
