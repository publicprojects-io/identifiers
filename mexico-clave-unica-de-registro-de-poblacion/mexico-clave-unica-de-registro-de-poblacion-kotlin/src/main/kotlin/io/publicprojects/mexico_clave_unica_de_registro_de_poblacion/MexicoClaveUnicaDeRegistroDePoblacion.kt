package io.publicprojects.mexico_clave_unica_de_registro_de_poblacion

/**
 * A Unique Population Registry Code (CURP) (Mexico) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each of the first surname, second surname, and given name; then a disambiguating character and a
 * trailing check digit. Required to register with IMSS, ISSSTE, and other public health
 * institutions.
 *
 * Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `mexico-clave-unica-de-registro-de-poblacion`:
 * same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00") // null
 * MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00").value // "GODE561231HDFRRN00"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class MexicoClaveUnicaDeRegistroDePoblacion private constructor(val value: String) : Comparable<MexicoClaveUnicaDeRegistroDePoblacion> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is MexicoClaveUnicaDeRegistroDePoblacion && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: MexicoClaveUnicaDeRegistroDePoblacion): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Unique Population Registry Code (CURP) (Mexico). The value is first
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
         * The identifier as the validator reads it: separators removed (none; the value is taken
         * exactly as given); nothing else is touched.
         *
         * [validate] calls this first, and [MexicoClaveUnicaDeRegistroDePoblacion] stores its
         * result. It never fails on a string: validation, not normalization, decides whether a
         * value is acceptable. Applying it twice gives the same result as applying it once.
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
        fun parse(value: String): MexicoClaveUnicaDeRegistroDePoblacion {
            validate(value)?.let { throw IdentifierException(it) }
            return MexicoClaveUnicaDeRegistroDePoblacion(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): MexicoClaveUnicaDeRegistroDePoblacion? = if (isValid(value)) MexicoClaveUnicaDeRegistroDePoblacion(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
            // else (lower case, spaces, punctuation) is Characters.
            if (s.isEmpty() || !s.all { it in '0'..'9' || it in 'A'..'Z' || it == 'Ñ' }) {
                return ErrorKind.CHARACTERS
            }
            // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
            if (s.codePointCount(0, s.length) != 18) {
                return ErrorKind.LENGTH
            }
            // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
            // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
            if (s.indexOf('Ñ') >= 0) {
                return ErrorKind.STRUCTURE
            }
            // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
            // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
            // consonants of the names (five letters together), 17 a digit or letter that tells apart
            // people with the same data (and marks the century), 18 the check digit.
            val sex = s[10]
            val shape = isUpper(s.substring(0, 4)) &&
                isDigits(s.substring(4, 10)) &&
                (sex == 'H' || sex == 'M' || sex == 'X') &&
                isUpper(s.substring(11, 16)) &&
                isUpperAlnum(s.substring(16, 17)) &&
                isDigits(s.substring(17, 18))
            // A character of the right kind in the wrong place is Structure.
            if (!shape) {
                return ErrorKind.STRUCTURE
            }
            // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
            // here, so 29 February is accepted for any year; an impossible day is Date.
            if (!isMonthDay(field(s.substring(6, 8)), field(s.substring(8, 10)))) {
                return ErrorKind.DATE
            }
            // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
            // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
            // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
            var sum = 0
            for (i in 0 until 17) {
                sum += curpValue(s[i]) * (18 - i)
            }
            // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
            return if ((10 - sum % 10) % 10 == s[17] - '0') null else ErrorKind.CHECKSUM
        }

        /** The value of a CURP character (a digit or an ASCII upper-case letter) in the checksum alphabet. */
        private fun curpValue(c: Char): Int {
            if (c in '0'..'9') {
                return c - '0'
            }
            if (c in 'A'..'N') {
                return c - 'A' + 10
            }
            return c - 'A' + 11
        }

        private fun compactUnchecked(value: String): String {
            // A CURP has no separators to strip, so the value is used exactly as given.
            return value
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/** True when [s] is non-empty and every character is an ASCII upper-case letter. */
private fun isUpper(s: String): Boolean = s.isNotEmpty() && s.all { it in 'A'..'Z' }

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }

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

/**
 * True when [month] and [day] could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known.
 */
private fun isMonthDay(month: Int, day: Int): Boolean = isCalendarDate(2000, month, day)
