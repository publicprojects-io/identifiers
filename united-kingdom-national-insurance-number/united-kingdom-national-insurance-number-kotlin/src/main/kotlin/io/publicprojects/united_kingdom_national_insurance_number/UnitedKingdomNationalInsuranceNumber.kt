package io.publicprojects.united_kingdom_national_insurance_number

/**
 * A National Insurance Number (NINO) (United Kingdom) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A.
 * The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O
 * is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO,
 * CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.
 *
 * Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
 * rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes
 * BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `united-kingdom-national-insurance-number`:
 * same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * UnitedKingdomNationalInsuranceNumber.validate("AB 12 34 56 C") // null
 * UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C").value // "AB123456C"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class UnitedKingdomNationalInsuranceNumber private constructor(val value: String) : Comparable<UnitedKingdomNationalInsuranceNumber> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is UnitedKingdomNationalInsuranceNumber && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: UnitedKingdomNationalInsuranceNumber): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a National Insurance Number (NINO) (United Kingdom). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.STRUCTURE]: a rule of the scheme is broken, such as an unassigned prefix, a
         *   reserved block, a region code that does not exist, or a serial that is never issued.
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
         * [validate] calls this first, and [UnitedKingdomNationalInsuranceNumber] stores its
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
        fun parse(value: String): UnitedKingdomNationalInsuranceNumber {
            validate(value)?.let { throw IdentifierException(it) }
            return UnitedKingdomNationalInsuranceNumber(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): UnitedKingdomNationalInsuranceNumber? = if (isValid(value)) UnitedKingdomNationalInsuranceNumber(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits and upper-case letters may appear (else CHARACTERS).
            if (!isUpperAlnum(s)) {
                return ErrorKind.CHARACTERS
            }
            // Two prefix letters, six digits and one suffix letter: nine characters (else LENGTH).
            if (s.length != 9) {
                return ErrorKind.LENGTH
            }
            // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
            // digits. Position 9: the suffix A, B, C or D.
            val shape = firstOk(s[0]) &&
                firstOk(s[1]) &&
                s[1] != 'O' &&
                isDigits(s.substring(2, 8)) &&
                s[8] in 'A'..'D'
            // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
            // (the last is used for temporary numbers). A bad shape or one of these is STRUCTURE.
            if (!shape || s.substring(0, 2) in listOf("BG", "GB", "KN", "NK", "NT", "TN", "ZZ")) {
                return ErrorKind.STRUCTURE
            }
            // There is no check digit, so the shape is all that can be verified.
            return null
        }
        /**
         * A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are never
         * used because they are easily misread.
         */
        private fun firstOk(c: Char): Boolean = c in 'A'..'Z' && "DFIQUV".indexOf(c) < 0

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

/** True when [s] is non-empty and every character is an ASCII digit or upper-case letter. */
private fun isUpperAlnum(s: String): Boolean =
    s.isNotEmpty() && s.all { it in '0'..'9' || it in 'A'..'Z' }
