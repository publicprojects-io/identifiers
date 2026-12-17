package io.publicprojects.south_africa_identity_number

/**
 * A South African Identity Number (South Africa) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four
 * encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0
 * citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern
 * cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.
 *
 * Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit,
 * and a Luhn check digit.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `south-africa-identity-number`: same rules,
 * same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * SouthAfricaIdentityNumber.validate("8001015009087") // null
 * SouthAfricaIdentityNumber.parse("8001015009087").value // "8001015009087"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class SouthAfricaIdentityNumber private constructor(val value: String) : Comparable<SouthAfricaIdentityNumber> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is SouthAfricaIdentityNumber && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: SouthAfricaIdentityNumber): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a South African Identity Number (South Africa). The value is first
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
         * [validate] calls this first, and [SouthAfricaIdentityNumber] stores its result. It never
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
        fun parse(value: String): SouthAfricaIdentityNumber {
            validate(value)?.let { throw IdentifierException(it) }
            return SouthAfricaIdentityNumber(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): SouthAfricaIdentityNumber? = if (isValid(value)) SouthAfricaIdentityNumber(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // A South African ID number is thirteen digits.
            checkDigits(s, 13)?.let { return it }
            // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
            // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
            if (!isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6)))) {
                return ErrorKind.DATE
            }
            // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
            // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
            if (s[10] != '0' && s[10] != '1') {
                return ErrorKind.STRUCTURE
            }
            // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
            // check over the whole number; failure is Checksum.
            return if (luhnValid(s)) null else ErrorKind.CHECKSUM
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
