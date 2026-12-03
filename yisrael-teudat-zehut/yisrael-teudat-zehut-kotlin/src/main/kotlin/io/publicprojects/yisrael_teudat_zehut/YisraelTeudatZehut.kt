package io.publicprojects.yisrael_teudat_zehut

/**
 * A Israeli Identity Number (Israel) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
 * digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
 * its own two digits summed, and the total must be a multiple of 10. Every resident registers with
 * a Kupat Cholim (statutory health fund) against this number.
 *
 * Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits
 * added, the total divisible by 10.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `yisrael-teudat-zehut`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * YisraelTeudatZehut.validate("000000018") // null
 * YisraelTeudatZehut.parse("000000018").value // "000000018"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class YisraelTeudatZehut private constructor(val value: String) : Comparable<YisraelTeudatZehut> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is YisraelTeudatZehut && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: YisraelTeudatZehut): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Israeli Identity Number (Israel). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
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
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [YisraelTeudatZehut] stores its result. It never fails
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
        fun parse(value: String): YisraelTeudatZehut {
            validate(value)?.let { throw IdentifierException(it) }
            return YisraelTeudatZehut(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): YisraelTeudatZehut? = if (isValid(value)) YisraelTeudatZehut(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // The full nine-digit form, including leading zeros, is required.
            checkDigits(s, 9)?.let { return it }
            // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
            val d = digitsOf(s)
            var total = 0
            for (i in d.indices) {
                // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
                val product = d[i] * (if (i % 2 == 0) 1 else 2)
                // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
                total += if (product > 9) product - 9 else product
            }
            // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
            return if (total % 10 == 0) null else ErrorKind.CHECKSUM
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
