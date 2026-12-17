package io.publicprojects.italia_codice_fiscale

/**
 * A Italian Fiscal Code (CF) (Italy) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
 * letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
 * for women), place of birth (4-character Belfiore code), and a final check letter. Example:
 * RSSMRA62B25E205I.
 *
 * Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
 * day (plus 40 for a woman), the place code, and a check letter from the odd and even position
 * tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back
 * before the date is checked.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `italia-codice-fiscale`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * ItaliaCodiceFiscale.validate("RSSMRA85T10A562S") // null
 * ItaliaCodiceFiscale.parse("RSSMRA85T10A562S").value // "RSSMRA85T10A562S"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class ItaliaCodiceFiscale private constructor(val value: String) : Comparable<ItaliaCodiceFiscale> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is ItaliaCodiceFiscale && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: ItaliaCodiceFiscale): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Italian Fiscal Code (CF) (Italy). The value is first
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
         * The identifier as the validator reads it: separators removed (removes spaces only);
         * nothing else is touched.
         *
         * [validate] calls this first, and [ItaliaCodiceFiscale] stores its result. It never fails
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
        fun parse(value: String): ItaliaCodiceFiscale {
            validate(value)?.let { throw IdentifierException(it) }
            return ItaliaCodiceFiscale(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): ItaliaCodiceFiscale? = if (isValid(value)) ItaliaCodiceFiscale(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        // Omocodia: when two people would get the same code, digits are replaced (from the right)
        // by these letters, L standing for 0, M for 1, ... V for 9.
        private const val OMOCODIA = "LMNPQRSTUV"
        // Month letters: A January, B February, C March, D April, E May, H June, L July,
        // M August, P September, R October, S November, T December.
        private const val MONTHS = "ABCDEHLMPRST"
        // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
        // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
        // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
        // fixed by the decree that defines the code. Even positions use the plain value.
        private val ODD = intArrayOf(
            1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
        )
        private fun validateCompact(s: String): ErrorKind? {
            // Only digits and upper-case letters may appear (else CHARACTERS).
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // Always sixteen characters (else LENGTH).
            if (s.length != 16) {
                return ErrorKind.LENGTH
            }
            // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
            // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
            // A letter where a number belongs, or vice versa, is a STRUCTURE error.
            val shape = isUpper(s.substring(0, 6)) &&
                numeric(s[6]) &&
                numeric(s[7]) &&
                isUpperChar(s[8]) &&
                numeric(s[9]) &&
                numeric(s[10]) &&
                isUpperChar(s[11]) &&
                numeric(s[12]) &&
                numeric(s[13]) &&
                numeric(s[14]) &&
                isUpperChar(s[15])
            if (!shape) {
                return ErrorKind.STRUCTURE
            }
            // Position 9 must be one of the twelve month letters; any other letter is DATE.
            val month = MONTHS.indexOf(s[8])
            if (month < 0) {
                return ErrorKind.DATE
            }
            // Positions 10-11 are the day of birth.
            var day = digit(s[9]) * 10 + digit(s[10])
            // Women have 40 added to the day (41-71); remove it to get the real day.
            if (day > 40) {
                day -= 40
            }
            // The year in positions 7-8 has no century, so the month (index + 1) and day only need
            // to exist in some year, 29 February included (else DATE).
            if (!isMonthDay(month + 1, day)) {
                return ErrorKind.DATE
            }
            // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
            // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
            // check is computed on the characters as written, omocodia letters included.
            var sum = 0
            for (i in 0 until 15) {
                val c = s[i]
                // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
                val value = if (c in '0'..'9') c - '0' else c - 'A'
                sum += if (i % 2 == 0) ODD[value] else value
            }
            // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
            return if (s[15] - 'A' == sum % 26) null else ErrorKind.CHECKSUM
        }
        /** True for an ASCII upper-case letter. */
        private fun isUpperChar(c: Char): Boolean = c in 'A'..'Z'
        /** A "numeric" position holds a digit or, after omocodia, its replacement letter. */
        private fun numeric(c: Char): Boolean = c in '0'..'9' || OMOCODIA.indexOf(c) >= 0
        /** Read a numeric position back as its digit, undoing any omocodia replacement. */
        private fun digit(c: Char): Int {
            val i = OMOCODIA.indexOf(c)
            return if (i >= 0) i else c - '0'
        }
        /** Spaces removed; see [compact]. */
        private fun compactUnchecked(value: String): String {
            // Only spaces are removed; letters are not re-cased, so lower case is reported later.
            return value.replace(" ", "")
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** True when [s] is non-empty and every character is an ASCII upper-case letter. */
private fun isUpper(s: String): Boolean = s.isNotEmpty() && s.all { it in 'A'..'Z' }

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }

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
