package io.publicprojects.iran_kod_e_melli

/**
 * A National Code (Iran) that has passed validate, held in its compact form; its companion object
 * holds the functions that validate one.
 *
 * Ten digits whose last digit is a check digit. The first nine digits are multiplied by
 * 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r
 * is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.
 *
 * Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2
 * modulo 11 (a remainder under 2 is the check itself, else 11 minus it).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `iran-kod-e-melli`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * IranKodEMelli.validate("0499370899") // null
 * IranKodEMelli.parse("0499370899").value // "0499370899"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class IranKodEMelli private constructor(val value: String) : Comparable<IranKodEMelli> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is IranKodEMelli && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: IranKodEMelli): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a National Code (Iran). The value is first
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
         * [validate] calls this first, and [IranKodEMelli] stores its result. It never fails on a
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
        fun parse(value: String): IranKodEMelli {
            validate(value)?.let { throw IdentifierException(it) }
            return IranKodEMelli(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): IranKodEMelli? = if (isValid(value)) IranKodEMelli(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // A national code is ten digits (the first three identify the issuing office).
            checkDigits(s, 10)?.let { return it }
            // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
            // common placeholder input, so ten identical digits are rejected as Structure.
            if (s.all { it == s[0] }) {
                return ErrorKind.STRUCTURE
            }
            val d = digitsOf(s)
            // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
            val remainder = weightedSum(d, intArrayOf(10, 9, 8, 7, 6, 5, 4, 3, 2)) % 11
            // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
            val check = if (remainder < 2) remainder else 11 - remainder
            // The tenth digit must equal the computed check, else Checksum.
            return if (check == d[9]) null else ErrorKind.CHECKSUM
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

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}
