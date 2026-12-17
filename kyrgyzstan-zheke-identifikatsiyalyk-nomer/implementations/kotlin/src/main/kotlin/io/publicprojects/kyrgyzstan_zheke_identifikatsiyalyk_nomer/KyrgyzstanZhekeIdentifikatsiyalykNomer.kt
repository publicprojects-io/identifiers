package io.publicprojects.kyrgyzstan_zheke_identifikatsiyalyk_nomer

/**
 * A Personal Identification Number (PIN) (Kyrgyzstan) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN).
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN); a legal entity's begins with 0.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer`:
 * same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("21501199010012") // null
 * KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012").value // "21501199010012"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class KyrgyzstanZhekeIdentifikatsiyalykNomer private constructor(val value: String) : Comparable<KyrgyzstanZhekeIdentifikatsiyalykNomer> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is KyrgyzstanZhekeIdentifikatsiyalykNomer && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: KyrgyzstanZhekeIdentifikatsiyalykNomer): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Personal Identification Number (PIN) (Kyrgyzstan). The value is first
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
         * [validate] calls this first, and [KyrgyzstanZhekeIdentifikatsiyalykNomer] stores its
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
        fun parse(value: String): KyrgyzstanZhekeIdentifikatsiyalykNomer {
            validate(value)?.let { throw IdentifierException(it) }
            return KyrgyzstanZhekeIdentifikatsiyalykNomer(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): KyrgyzstanZhekeIdentifikatsiyalykNomer? = if (isValid(value)) KyrgyzstanZhekeIdentifikatsiyalykNomer(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // A personal identification number (PIN) is fourteen digits.
            checkDigits(s, 14)?.let { return it }
            // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
            // Structure.
            if (!(s[0] == '1' || s[0] == '2')) {
                return ErrorKind.STRUCTURE
            }
            // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
            // digit is not checked because its algorithm is not published.
            return if (isCalendarDate(field(s.substring(5, 9)), field(s.substring(3, 5)), field(s.substring(1, 3)))) {
                null
            } else {
                ErrorKind.DATE
            }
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
