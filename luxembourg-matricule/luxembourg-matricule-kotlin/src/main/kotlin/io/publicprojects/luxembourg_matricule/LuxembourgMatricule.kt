package io.publicprojects.luxembourg_matricule

/**
 * A National Identification Number (Matricule) (Luxembourg) that has passed validate, held in its
 * compact form; its companion object holds the functions that validate one.
 *
 * Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
 * (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
 * digit computed over the first eleven digits; the thirteenth digit is a second, independent check
 * digit computed with the Verhoeff algorithm over the first eleven digits.
 *
 * Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
 * first eleven digits, and a Verhoeff check digit over the same eleven digits.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `luxembourg-matricule`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * LuxembourgMatricule.validate("1893 1201 05732") // null
 * LuxembourgMatricule.parse("1893 1201 05732").value // "1893120105732"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class LuxembourgMatricule private constructor(val value: String) : Comparable<LuxembourgMatricule> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is LuxembourgMatricule && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: LuxembourgMatricule): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a National Identification Number (Matricule) (Luxembourg). The value is first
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
         * [validate] calls this first, and [LuxembourgMatricule] stores its result. It never fails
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
        fun parse(value: String): LuxembourgMatricule {
            validate(value)?.let { throw IdentifierException(it) }
            return LuxembourgMatricule(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): LuxembourgMatricule? = if (isValid(value)) LuxembourgMatricule(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
            checkDigits(s, 13)?.let { return it }
            // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
            // date must exist (else DATE).
            if (!isCalendarDate(field(s.substring(0, 4)), field(s.substring(4, 6)), field(s.substring(6, 8)))) {
                return ErrorKind.DATE
            }
            // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
            // together must pass the Luhn test.
            val luhn = luhnValid(s.substring(0, 12))
            // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
            // digit), so it is tested on those eleven followed by the last digit.
            val verhoeff = verhoeffValid(s.substring(0, 11) + s.substring(12))
            // Both check digits must hold; either failing is CHECKSUM.
            return if (luhn && verhoeff) null else ErrorKind.CHECKSUM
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

/** True when [digits] (check digit last) passes the Luhn check (ISO/IEC 7812-1). */
private fun luhnValid(digits: String): Boolean {
    if (!isDigits(digits)) {
        return false
    }
    var sum = 0
    for (i in digits.indices) {
        var d = digits[digits.length - 1 - i] - '0'
        if (i % 2 == 1) {
            d *= 2
            if (d > 9) {
                d -= 9
            }
        }
        sum += d
    }
    return sum % 10 == 0
}

/** True when [digits] (check digit last) passes the Verhoeff check. */
private fun verhoeffValid(digits: String): Boolean {
    val d = arrayOf(
        intArrayOf(0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
        intArrayOf(1, 2, 3, 4, 0, 6, 7, 8, 9, 5),
        intArrayOf(2, 3, 4, 0, 1, 7, 8, 9, 5, 6),
        intArrayOf(3, 4, 0, 1, 2, 8, 9, 5, 6, 7),
        intArrayOf(4, 0, 1, 2, 3, 9, 5, 6, 7, 8),
        intArrayOf(5, 9, 8, 7, 6, 0, 4, 3, 2, 1),
        intArrayOf(6, 5, 9, 8, 7, 1, 0, 4, 3, 2),
        intArrayOf(7, 6, 5, 9, 8, 2, 1, 0, 4, 3),
        intArrayOf(8, 7, 6, 5, 9, 3, 2, 1, 0, 4),
        intArrayOf(9, 8, 7, 6, 5, 4, 3, 2, 1, 0),
    )
    val p = arrayOf(
        intArrayOf(0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
        intArrayOf(1, 5, 7, 6, 2, 8, 3, 0, 9, 4),
        intArrayOf(5, 8, 0, 3, 7, 9, 6, 1, 4, 2),
        intArrayOf(8, 9, 1, 6, 0, 4, 3, 5, 2, 7),
        intArrayOf(9, 4, 5, 3, 1, 2, 6, 8, 7, 0),
        intArrayOf(4, 2, 8, 6, 5, 7, 3, 9, 0, 1),
        intArrayOf(2, 7, 9, 3, 8, 0, 6, 4, 1, 5),
        intArrayOf(7, 0, 4, 6, 9, 1, 3, 2, 5, 8),
    )
    if (!isDigits(digits)) {
        return false
    }
    var c = 0
    for (i in digits.indices) {
        c = d[c][p[i % 8][digits[digits.length - 1 - i] - '0']]
    }
    return c == 0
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
