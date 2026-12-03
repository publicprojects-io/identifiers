package io.publicprojects.cesko_rodne_cislo

/**
 * A Birth Number / National Identification Number (Czech Republic) that has passed validate, held
 * in its compact form; its companion object holds the functions that validate one.
 *
 * Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of
 * birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial
 * numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for
 * people born before 1 January 1954). A ten-digit number must be divisible by 11.
 *
 * YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
 * divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
 * The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `cesko-rodne-cislo`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * CeskoRodneCislo.validate("736028/5163") // null
 * CeskoRodneCislo.parse("736028/5163").value // "7360285163"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class CeskoRodneCislo private constructor(val value: String) : Comparable<CeskoRodneCislo> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is CeskoRodneCislo && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: CeskoRodneCislo): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Birth Number / National Identification Number (Czech Republic). The value is first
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
         * [validate] calls this first, and [CeskoRodneCislo] stores its result. It never fails on a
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
        fun parse(value: String): CeskoRodneCislo {
            validate(value)?.let { throw IdentifierException(it) }
            return CeskoRodneCislo(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): CeskoRodneCislo? = if (isValid(value)) CeskoRodneCislo(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS); nine (old format) or ten (with check digit), else LENGTH.
            checkDigits(s, 9, 10)?.let { return it }
            // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
            val yy = field(s.substring(0, 2))
            var month = field(s.substring(2, 4))
            val day = field(s.substring(4, 6))
            // The nine-digit form was only issued before 1954; a nine-digit number with a year of
            // 54 or above is not a shape that exists (STRUCTURE).
            if (s.length == 9 && yy >= 54) {
                return ErrorKind.STRUCTURE
            }
            // Women have 50 added to the month; remove it.
            if (month > 50) {
                month -= 50
            }
            // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
            // remove that too (a woman's month can thus be 71-82).
            if (month > 20) {
                month -= 20
            }
            // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
            // the 2000s; everything else is from the 1900s.
            val year = if (s.length == 10 && yy < 54) 2000 + yy else 1900 + yy
            // The full date must exist in that year (else DATE).
            if (!isCalendarDate(year, month, day)) {
                return ErrorKind.DATE
            }
            // The old nine-digit numbers have no check digit, so a valid date is all there is.
            if (s.length == 9) {
                return null
            }
            // Positions 1-9 and the check digit in position 10.
            val first9 = number(s.substring(0, 9))
            val check = number(s.substring(9))
            // The check digit makes the whole ten-digit number divisible by 11. When the first nine
            // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
            // a check of 0 instead. Neither case holding is a CHECKSUM error.
            if (number(s) % 11 == 0L || (first9 % 11 == 10L && check == 0L)) {
                return null
            }
            return ErrorKind.CHECKSUM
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
