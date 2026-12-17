package io.publicprojects.mongol_registriin_dugaar

/**
 * A Civil Registration Number (Mongolia) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
 * birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
 * even female) and a control digit whose algorithm is not published.
 *
 * Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
 * date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd
 * male, even female) and a control digit whose algorithm is not published.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `mongol-registriin-dugaar`: same rules, same
 * error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * MongolRegistriinDugaar.validate("\u0423\u041190010112") // null
 * MongolRegistriinDugaar.parse("\u0423\u041190010112").value // "\u0423\u041190010112"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class MongolRegistriinDugaar private constructor(val value: String) : Comparable<MongolRegistriinDugaar> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is MongolRegistriinDugaar && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: MongolRegistriinDugaar): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Civil Registration Number (Mongolia). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
         * - [ErrorKind.DATE]: the embedded date of birth is not a real calendar date.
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
         * [validate] calls this first, and [MongolRegistriinDugaar] stores its result. It never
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
        fun parse(value: String): MongolRegistriinDugaar {
            validate(value)?.let { throw IdentifierException(it) }
            return MongolRegistriinDugaar(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): MongolRegistriinDugaar? = if (isValid(value)) MongolRegistriinDugaar(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
        private const val LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ"
        // The same letters as Unicode code points, so a character is matched as a code point.
        private val LETTER_CODES: IntArray = LETTERS.codePoints().toArray()
        /** True when the code point is one of the Mongolian Cyrillic upper-case letters. */
        private fun letter(c: Int): Boolean = c in LETTER_CODES
        /** True when the code point is an ASCII digit. */
        private fun asciiDigit(c: Int): Boolean = c in '0'.code..'9'.code
        private fun validateCompact(s: String): ErrorKind? {
            // The value as Unicode code points, the characters Rust counts.
            val chars = s.codePoints().toArray()
            // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
            // fails too); anything else is Characters.
            if (chars.isEmpty() || !chars.all { asciiDigit(it) || letter(it) }) {
                return ErrorKind.CHARACTERS
            }
            // Two letters and eight digits: ten characters (not bytes), else Length.
            if (chars.size != 10) {
                return ErrorKind.LENGTH
            }
            // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
            if (!(letter(chars[0]) && letter(chars[1]) && (2 until 10).all { asciiDigit(chars[it]) })) {
                return ErrorKind.STRUCTURE
            }
            // The eight digits, now ASCII, so string positions are character positions.
            val d = String(chars, 2, 8)
            // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
            val rawMonth = field(d.substring(2, 4))
            val year = if (rawMonth > 20) 2000 + field(d.substring(0, 2)) else 1900 + field(d.substring(0, 2))
            val month = if (rawMonth > 20) rawMonth - 20 else rawMonth
            // The birth date must be a real day, else Date. The control digit is not checked.
            return if (isCalendarDate(year, month, field(d.substring(4, 6)))) null else ErrorKind.DATE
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
