package io.publicprojects.slovenija_emso

/**
 * A Unique Master Citizen Number (EMŠO) (Slovenia) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the
 * year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19
 * Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89
 * Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex
 * and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined
 * in Article 4 of the Regulation on the way of assigning the personal identification number.
 *
 * Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a
 * two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus
 * the remainder; 11 gives 0, and 10 is never issued).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `slovenija-emso`: same rules, same error kinds,
 * same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * SlovenijaEmso.validate("0101006500006") // null
 * SlovenijaEmso.parse("0101006500006").value // "0101006500006"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class SlovenijaEmso private constructor(val value: String) : Comparable<SlovenijaEmso> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is SlovenijaEmso && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: SlovenijaEmso): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Unique Master Citizen Number (EMŠO) (Slovenia). The value is first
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
         * [validate] calls this first, and [SlovenijaEmso] stores its result. It never fails on a
         * string: validation, not normalization, decides whether a value is acceptable. Applying it
         * twice gives the same result as applying it once.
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
        fun parse(value: String): SlovenijaEmso {
            validate(value)?.let { throw IdentifierException(it) }
            return SlovenijaEmso(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): SlovenijaEmso? = if (isValid(value)) SlovenijaEmso(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
            checkDigits(s, 13)?.let { return it }
            // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
            val d = digitsOf(s)
            // Positions 5-7 are the last three digits of the year of birth.
            val yyy = field(s.substring(4, 7))
            // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
            // is 1976).
            val year = if (yyy < 100) 2000 + yyy else 1000 + yyy
            // Positions 3-4 month and 1-2 day; the full date must exist (else DATE).
            if (!isCalendarDate(year, field(s.substring(2, 4)), field(s.substring(0, 2)))) {
                return ErrorKind.DATE
            }
            // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
            // minus the remainder modulo 11, with 11 written as 0.
            val n = 11 - weightedSum(d, intArrayOf(7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2)) % 11
            val check = if (n == 11) 0 else n
            // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
            // thirteenth digit must match. Both failures are CHECKSUM.
            return if (check != 10 && check == d[12]) null else ErrorKind.CHECKSUM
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
