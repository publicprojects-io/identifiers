package io.publicprojects.turkiye_tc_kimlik_numarasi

/**
 * A Turkish Republic Identity Number (Turkey) that has passed validate, held in its compact form;
 * its companion object holds the functions that validate one.
 *
 * Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits
 * 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the
 * sum of the first ten digits. The eleventh digit is always even.
 *
 * Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus
 * (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `turkiye-tc-kimlik-numarasi`: same rules, same
 * error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * TurkiyeTcKimlikNumarasi.validate("10000000146") // null
 * TurkiyeTcKimlikNumarasi.parse("10000000146").value // "10000000146"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class TurkiyeTcKimlikNumarasi private constructor(val value: String) : Comparable<TurkiyeTcKimlikNumarasi> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is TurkiyeTcKimlikNumarasi && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: TurkiyeTcKimlikNumarasi): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Turkish Republic Identity Number (Turkey). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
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
         * [validate] calls this first, and [TurkiyeTcKimlikNumarasi] stores its result. It never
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
        fun parse(value: String): TurkiyeTcKimlikNumarasi {
            validate(value)?.let { throw IdentifierException(it) }
            return TurkiyeTcKimlikNumarasi(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): TurkiyeTcKimlikNumarasi? = if (isValid(value)) TurkiyeTcKimlikNumarasi(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
            checkDigits(s, 11)?.let { return it }
            // Numbers are never issued with a leading zero (STRUCTURE).
            if (s.startsWith("0")) {
                return ErrorKind.STRUCTURE
            }
            // Signed digit values, because the first check subtracts and can go negative (Kotlin Ints
            // are signed already).
            val d = digitsOf(s)
            // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
            val odd = d[0] + d[2] + d[4] + d[6] + d[8]
            // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
            val even = d[1] + d[3] + d[5] + d[7]
            // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
            // The floor modulo keeps the result in 0..10 even when the difference is negative.
            if (Math.floorMod(odd * 7 - even, 10) != d[9]) {
                return ErrorKind.CHECKSUM
            }
            // Second check digit (position 11): the last digit of the sum of the first ten digits.
            var sum = 0
            for (i in 0 until 10) {
                sum += d[i]
            }
            return if (sum % 10 == d[10]) null else ErrorKind.CHECKSUM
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
