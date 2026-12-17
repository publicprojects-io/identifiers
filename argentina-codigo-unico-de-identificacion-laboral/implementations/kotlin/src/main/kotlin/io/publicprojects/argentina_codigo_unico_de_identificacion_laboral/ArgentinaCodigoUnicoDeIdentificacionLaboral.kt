package io.publicprojects.argentina_codigo_unico_de_identificacion_laboral

/**
 * A Unique Labour Identification Code (CUIL) (Argentina) that has passed validate, held in its
 * compact form; its companion object holds the functions that validate one.
 *
 * Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
 * male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
 * (national identity document) number, and a Modulus-11 check digit computed over the ten preceding
 * digits.
 *
 * Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
 * weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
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
 * `argentina-codigo-unico-de-identificacion-laboral`: same rules, same error kinds, same worked
 * examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("20-12345678-6") // null
 * ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6").value // "20123456786"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class ArgentinaCodigoUnicoDeIdentificacionLaboral private constructor(val value: String) : Comparable<ArgentinaCodigoUnicoDeIdentificacionLaboral> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is ArgentinaCodigoUnicoDeIdentificacionLaboral && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: ArgentinaCodigoUnicoDeIdentificacionLaboral): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Unique Labour Identification Code (CUIL) (Argentina). The value is first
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
         * [validate] calls this first, and [ArgentinaCodigoUnicoDeIdentificacionLaboral] stores its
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
        fun parse(value: String): ArgentinaCodigoUnicoDeIdentificacionLaboral {
            validate(value)?.let { throw IdentifierException(it) }
            return ArgentinaCodigoUnicoDeIdentificacionLaboral(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): ArgentinaCodigoUnicoDeIdentificacionLaboral? = if (isValid(value)) ArgentinaCodigoUnicoDeIdentificacionLaboral(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
            checkDigits(s, 11)?.let { return it }
            // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
            // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
            if (s.substring(0, 2) !in listOf("20", "23", "24", "27", "30", "33", "34")) {
                return ErrorKind.STRUCTURE
            }
            val d = digitsOf(s)
            // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
            // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
            val n = 11 - weightedSum(d, intArrayOf(5, 4, 3, 2, 7, 6, 5, 4, 3, 2)) % 11
            val check = if (n == 11) 0 else n
            // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
            // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
            return if (check != 10 && check == d[10]) null else ErrorKind.CHECKSUM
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
