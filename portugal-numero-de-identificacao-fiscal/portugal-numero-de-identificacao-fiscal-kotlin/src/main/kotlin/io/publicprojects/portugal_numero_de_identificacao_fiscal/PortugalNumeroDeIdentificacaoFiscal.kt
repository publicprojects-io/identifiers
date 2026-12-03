package io.publicprojects.portugal_numero_de_identificacao_fiscal

/**
 * A Tax Identification Number (NIF) (Portugal) that has passed validate, held in its compact form;
 * its companion object holds the functions that validate one.
 *
 * Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes
 * the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to
 * withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71
 * non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated
 * by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders
 * (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents
 * without permanent establishment; 99 civil societies without legal personality.
 *
 * Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10
 * or 11.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `portugal-numero-de-identificacao-fiscal`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * PortugalNumeroDeIdentificacaoFiscal.validate("123456789") // null
 * PortugalNumeroDeIdentificacaoFiscal.parse("123456789").value // "123456789"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class PortugalNumeroDeIdentificacaoFiscal private constructor(val value: String) : Comparable<PortugalNumeroDeIdentificacaoFiscal> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is PortugalNumeroDeIdentificacaoFiscal && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: PortugalNumeroDeIdentificacaoFiscal): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Tax Identification Number (NIF) (Portugal). The value is first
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
         * [validate] calls this first, and [PortugalNumeroDeIdentificacaoFiscal] stores its result.
         * It never fails on a string: validation, not normalization, decides whether a value is
         * acceptable. Applying it twice gives the same result as applying it once.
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
        fun parse(value: String): PortugalNumeroDeIdentificacaoFiscal {
            validate(value)?.let { throw IdentifierException(it) }
            return PortugalNumeroDeIdentificacaoFiscal(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): PortugalNumeroDeIdentificacaoFiscal? = if (isValid(value)) PortugalNumeroDeIdentificacaoFiscal(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly nine (else LENGTH).
            checkDigits(s, 9)?.let { return it }
            // Digit values: d[0..8] the number, d[8] the check digit.
            val d = digitsOf(s)
            // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
            // remainder modulo 11, so 1 to 11.
            val check = 11 - weightedSum(d, intArrayOf(9, 8, 7, 6, 5, 4, 3, 2)) % 11
            // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
            // must match; otherwise CHECKSUM.
            return if ((if (check >= 10) 0 else check) == d[8]) null else ErrorKind.CHECKSUM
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
