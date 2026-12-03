package io.publicprojects.singapore_national_registration_identity_card

/**
 * A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
 * (Singapore) that has passed validate, held in its compact form; its companion object holds the
 * functions that validate one.
 *
 * One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
 * foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
 * letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
 * products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping
 * (10 - remainder) through a lookup table to a letter.
 *
 * A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
 * digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
 * JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate
 * `singapore-national-registration-identity-card`: same rules, same error kinds, same worked
 * examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * SingaporeNationalRegistrationIdentityCard.validate("S1234567D") // null
 * SingaporeNationalRegistrationIdentityCard.parse("S1234567D").value // "S1234567D"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class SingaporeNationalRegistrationIdentityCard private constructor(val value: String) : Comparable<SingaporeNationalRegistrationIdentityCard> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is SingaporeNationalRegistrationIdentityCard && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: SingaporeNationalRegistrationIdentityCard): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore). The value is first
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
         * [validate] calls this first, and [SingaporeNationalRegistrationIdentityCard] stores its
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
        fun parse(value: String): SingaporeNationalRegistrationIdentityCard {
            validate(value)?.let { throw IdentifierException(it) }
            return SingaporeNationalRegistrationIdentityCard(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): SingaporeNationalRegistrationIdentityCard? = if (isValid(value)) SingaporeNationalRegistrationIdentityCard(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // Prefix letter, seven digits and check letter: nine characters.
            if (s.length != 9) {
                return ErrorKind.LENGTH
            }
            val first = s[0]
            // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
            // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
            // position 9 is a letter. Characters in the wrong places are Structure.
            val prefix = first == 'S' || first == 'T' || first == 'F' || first == 'G'
            if (!prefix || !isDigits(s.substring(1, 8)) || !isUpper(s.substring(8, 9))) {
                return ErrorKind.STRUCTURE
            }
            // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
            // from the 1900s series (S and F) for the same seven digits.
            val offset = if (first == 'T' || first == 'G') 4 else 0
            // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
            val sum = weightedSum(digitsOf(s.substring(1, 8)), intArrayOf(2, 7, 6, 5, 4, 3, 2)) + offset
            // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
            // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
            val table = if (first == 'S' || first == 'T') "JZIHGFEDCBA" else "XWUTRQPNMLK"
            // The looked-up letter must equal the ninth character, else Checksum.
            return if (table[sum % 11] == s[8]) null else ErrorKind.CHECKSUM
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
