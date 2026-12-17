package io.publicprojects.latvija_personas_kods

/**
 * A Personal Code (Latvia) that has passed validate, held in its compact form; its companion object
 * holds the functions that validate one.
 *
 * Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century
 * sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is
 * a check digit.
 *
 * Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older
 * code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial,
 * and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten
 * digits) modulo 11 modulo 10.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `latvija-personas-kods`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * LatvijaPersonasKods.validate("161175-19997") // null
 * LatvijaPersonasKods.parse("161175-19997").value // "16117519997"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class LatvijaPersonasKods private constructor(val value: String) : Comparable<LatvijaPersonasKods> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is LatvijaPersonasKods && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: LatvijaPersonasKods): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Personal Code (Latvia). The value is first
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
         * [validate] calls this first, and [LatvijaPersonasKods] stores its result. It never fails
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
        fun parse(value: String): LatvijaPersonasKods {
            validate(value)?.let { throw IdentifierException(it) }
            return LatvijaPersonasKods(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): LatvijaPersonasKods? = if (isValid(value)) LatvijaPersonasKods(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
            checkDigits(s, 11)?.let { return it }
            // New-style codes start with 32 and are otherwise random: no date and no check digit,
            // so nothing more can be verified.
            if (s.startsWith("32")) {
                return null
            }
            // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
            val d = digitsOf(s)
            // Position 7 is the century: 0, 1 or 2. Anything higher is STRUCTURE.
            if (d[6] > 2) {
                return ErrorKind.STRUCTURE
            }
            // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
            val century = 1800 + d[6] * 100
            // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else DATE).
            if (!isCalendarDate(
                    century + field(s.substring(4, 6)),
                    field(s.substring(2, 4)),
                    field(s.substring(0, 2)),
                )
            ) {
                return ErrorKind.DATE
            }
            // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
            // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
            val sum = weightedSum(d, intArrayOf(1, 6, 3, 7, 9, 10, 5, 8, 4, 2))
            // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
            // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the floor modulo is just
            // safe.
            val check = Math.floorMod(1101 - sum, 11) % 10
            // The eleventh digit must match; otherwise CHECKSUM.
            return if (check == d[10]) null else ErrorKind.CHECKSUM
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
