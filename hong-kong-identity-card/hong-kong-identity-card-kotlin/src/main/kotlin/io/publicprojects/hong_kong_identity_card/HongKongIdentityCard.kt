package io.publicprojects.hong_kong_identity_card

/**
 * A Hong Kong Identity Card Number (Hong Kong) that has passed validate, held in its compact form;
 * its companion object holds the functions that validate one.
 *
 * One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
 * digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
 * space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check
 * digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the
 * result is 10).
 *
 * One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
 * letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo
 * 11 (10 is A, 11 is 0).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `hong-kong-identity-card`: same rules, same
 * error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * HongKongIdentityCard.validate("A123456(3)") // null
 * HongKongIdentityCard.parse("A123456(3)").value // "A1234563"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class HongKongIdentityCard private constructor(val value: String) : Comparable<HongKongIdentityCard> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is HongKongIdentityCard && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: HongKongIdentityCard): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Hong Kong Identity Card Number (Hong Kong). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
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
         * The identifier as the validator reads it: separators removed (also removes the brackets
         * around the check digit); nothing else is touched.
         *
         * [validate] calls this first, and [HongKongIdentityCard] stores its result. It never fails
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
        fun parse(value: String): HongKongIdentityCard {
            validate(value)?.let { throw IdentifierException(it) }
            return HongKongIdentityCard(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): HongKongIdentityCard? = if (isValid(value)) HongKongIdentityCard(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only upper-case letters and digits remain once separators and brackets are removed.
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // The number of leading letters: one for most cards, two for some later series.
            var letters = 0
            while (letters < s.length && s[letters] in 'A'..'Z') {
                letters++
            }
            val last = s[s.length - 1]
            // The layout: one or two letters, then six digits, then the check character (a digit or
            // A for the value 10), so the total length is the letter count plus seven.
            val shape = letters in 1..2 &&
                s.length == letters + 7 &&
                isDigits(s.substring(letters, letters + 6)) &&
                (last in '0'..'9' || last == 'A')
            // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
            if (!shape) {
                return if (s.length in 8..9) ErrorKind.STRUCTURE else ErrorKind.LENGTH
            }
            // Letter values: A is 10 through Z at 35.
            // The checksum always uses two letter slots. With one letter the empty first slot counts
            // as a space, value 36; with two letters both are converted. The character at index
            // letters - 1 is the last letter.
            val values = IntArray(8)
            values[0] = if (letters == 1) 36 else s[0] - 'A' + 10
            values[1] = s[letters - 1] - 'A' + 10
            // Then the six digits, giving eight values in all.
            digitsOf(s.substring(letters, letters + 6)).copyInto(values, 2)
            // The eight values are weighted 9 down to 2 from the left.
            val sum = weightedSum(values, intArrayOf(9, 8, 7, 6, 5, 4, 3, 2))
            // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
            // 1 to 9 are written as that digit.
            val n = 11 - sum % 11
            val expected = if (n == 11) '0' else if (n == 10) 'A' else '0' + n
            // The computed character must equal the last character, else Checksum.
            return if (expected == last) null else ErrorKind.CHECKSUM
        }

        private fun compactUnchecked(value: String): String {
            // Remove the usual separators, then the brackets printed around the check digit, so
            // "A123456(3)" becomes "A1234563".
            return stripSeparators(value).replace("(", "").replace(")", "")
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

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}
