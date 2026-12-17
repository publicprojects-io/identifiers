package io.publicprojects.sverige_personnummer

/**
 * A Personal Identity Number (Sweden) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in
 * automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ
 * is the individual serial number whose third digit is odd for males and even for females, and Q is
 * a Luhn check digit.
 *
 * Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
 * form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that
 * marks someone aged 100 or more is a separator here.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `sverige-personnummer`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * SverigePersonnummer.validate("811218-9876") // null
 * SverigePersonnummer.parse("811218-9876").value // "8112189876"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class SverigePersonnummer private constructor(val value: String) : Comparable<SverigePersonnummer> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is SverigePersonnummer && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: SverigePersonnummer): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Personal Identity Number (Sweden). The value is first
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
         * The identifier as the validator reads it: separators removed (also removes "+"); nothing
         * else is touched.
         *
         * [validate] calls this first, and [SverigePersonnummer] stores its result. It never fails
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
        fun parse(value: String): SverigePersonnummer {
            validate(value)?.let { throw IdentifierException(it) }
            return SverigePersonnummer(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): SverigePersonnummer? = if (isValid(value)) SverigePersonnummer(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), ten or twelve of them (else LENGTH).
            checkDigits(s, 10, 12)?.let { return it }
            // The twelve-digit form only adds the two century digits in front, so dropping them gives
            // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
            val ten = if (s.length == 12) s.substring(2) else s
            // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
            val mm = field(ten.substring(2, 4))
            var dd = field(ten.substring(4, 6))
            // A samordningsnummer (coordination number, for people not registered as residents)
            // adds 60 to the day of birth; subtract it to recover the real day.
            if (dd > 60) {
                dd -= 60
            }
            // With a four-digit year the full calendar date can be checked, leap years included.
            // With only YY the century is unknown, so just the month and day ranges are checked.
            val dateOk = if (s.length == 12) {
                isCalendarDate(field(s.substring(0, 4)), mm, dd)
            } else {
                mm in 1..12 && dd in 1..31
            }
            // An impossible date is reported as DATE.
            if (!dateOk) {
                return ErrorKind.DATE
            }
            // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
            // ten digits; the century digits of the long form are not part of it.
            return if (luhnValid(ten)) null else ErrorKind.CHECKSUM
        }
        /** Separators and "+" removed; see [compact]. */
        private fun compactUnchecked(value: String): String {
            // Remove the usual separators, and also "+", which in the printed form replaces "-" for
            // people aged 100 or more and so carries no information the digits need.
            return stripSeparators(value).replace("+", "")
        }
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
