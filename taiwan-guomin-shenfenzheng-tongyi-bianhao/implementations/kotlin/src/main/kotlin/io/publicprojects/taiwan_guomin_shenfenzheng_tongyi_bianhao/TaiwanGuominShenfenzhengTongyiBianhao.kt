package io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao

/**
 * A National Identification Card Number (Taiwan) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * One uppercase letter for the household-registration office, then nine digits. The first digit is
 * 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
 * check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
 * order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
 * 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
 *
 * A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao`:
 * same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * TaiwanGuominShenfenzhengTongyiBianhao.validate("A123456789") // null
 * TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789").value // "A123456789"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class TaiwanGuominShenfenzhengTongyiBianhao private constructor(val value: String) : Comparable<TaiwanGuominShenfenzhengTongyiBianhao> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is TaiwanGuominShenfenzhengTongyiBianhao && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: TaiwanGuominShenfenzhengTongyiBianhao): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a National Identification Card Number (Taiwan). The value is first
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
         * [validate] calls this first, and [TaiwanGuominShenfenzhengTongyiBianhao] stores its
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
        fun parse(value: String): TaiwanGuominShenfenzhengTongyiBianhao {
            validate(value)?.let { throw IdentifierException(it) }
            return TaiwanGuominShenfenzhengTongyiBianhao(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): TaiwanGuominShenfenzhengTongyiBianhao? = if (isValid(value)) TaiwanGuominShenfenzhengTongyiBianhao(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only upper-case letters and digits occur; anything else is Characters.
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // One letter and nine digits: ten characters.
            if (s.length != 10) {
                return ErrorKind.LENGTH
            }
            // Position 1 is the letter of the city or county of first registration. Position 2 is the
            // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
            // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
            val sex = s[1]
            val sexOk = sex == '1' || sex == '2' || sex == '8' || sex == '9'
            if (!isUpper(s.substring(0, 1)) || !sexOk || !isDigits(s.substring(1))) {
                return ErrorKind.STRUCTURE
            }
            // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
            // and sit out of alphabetical order, I=34 and O=35).
            val letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO"
            // The two-digit code for the first letter (its index in that order plus 10).
            val code = maxOf(letters.indexOf(s[0]), 0) + 10
            // The nine digits after the letter: sex digit, seven serial digits, check digit.
            val d = digitsOf(s.substring(1))
            // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
            // eight digits, and 1 to the check digit d[8].
            val sum = code / 10 + code % 10 * 9 + weightedSum(d, intArrayOf(8, 7, 6, 5, 4, 3, 2, 1)) + d[8]
            // The total must be a multiple of 10, else Checksum.
            return if (sum % 10 == 0) null else ErrorKind.CHECKSUM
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

/** True when [s] is non-empty and every character is an ASCII upper-case letter. */
private fun isUpper(s: String): Boolean = s.isNotEmpty() && s.all { it in 'A'..'Z' }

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
