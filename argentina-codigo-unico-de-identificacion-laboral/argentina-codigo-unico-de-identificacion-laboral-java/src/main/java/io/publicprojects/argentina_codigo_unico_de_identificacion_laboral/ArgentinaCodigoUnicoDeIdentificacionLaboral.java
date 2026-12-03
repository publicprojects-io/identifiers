package io.publicprojects.argentina_codigo_unico_de_identificacion_laboral;

import java.util.Objects;
import java.util.Optional;

/**
 * A Unique Labour Identification Code (CUIL) (Argentina) that has passed validate, held in its
 * compact form, together with the static methods that validate one.
 *
 * <p>Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
 * weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("20-12345678-6"); // Optional.empty
 * ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6").value(); // "20123456786"
 * }</pre>
 */
public final class ArgentinaCodigoUnicoDeIdentificacionLaboral implements Comparable<ArgentinaCodigoUnicoDeIdentificacionLaboral> {
    private final String value;

    private ArgentinaCodigoUnicoDeIdentificacionLaboral(String value) {
        this.value = value;
    }

    /**
     * Validates a Unique Labour Identification Code (CUIL) (Argentina). The value is first reduced to
     * its {@link #compact(String)} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
     *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
     *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
     *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
     *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
     * </ul>
     *
     * @param value the identifier as typed or stored, with or without separators
     * @return empty when every rule passes, otherwise the first rule broken. A passing value is
     *     well formed; it is not proof that the identifier was issued.
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<ErrorKind> validate(String value) {
        Objects.requireNonNull(value, "value");
        // Separators are removed first, then the identifier's own rules run on what remains.
        return Optional.ofNullable(validateCompact(compactUnchecked(value)));
    }

    /**
     * True when {@link #validate(String)} accepts the identifier.
     *
     * @param value the identifier as typed or stored
     * @return whether the identifier is well formed
     * @throws NullPointerException if {@code value} is null
     */
    public static boolean isValid(String value) {
        return validate(value).isEmpty();
    }

    /**
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
     * touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link ArgentinaCodigoUnicoDeIdentificacionLaboral} stores its result. It
     * never fails on a string: validation, not normalization, decides whether a value is
     * acceptable. Applying it twice gives the same result as applying it once.
     *
     * @param value the identifier as typed or stored
     * @return the compact form
     * @throws NullPointerException if {@code value} is null
     */
    public static String compact(String value) {
        Objects.requireNonNull(value, "value");
        return compactUnchecked(value);
    }

    /**
     * Validates the identifier and keeps its {@link #compact(String)} form.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier
     * @throws IdentifierException naming the first rule broken
     * @throws NullPointerException if {@code value} is null
     */
    public static ArgentinaCodigoUnicoDeIdentificacionLaboral parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new ArgentinaCodigoUnicoDeIdentificacionLaboral(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<ArgentinaCodigoUnicoDeIdentificacionLaboral> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new ArgentinaCodigoUnicoDeIdentificacionLaboral(normalized)) : Optional.empty();
    }

    /**
     * The identifier in its {@link #compact(String)} form.
     *
     * @return the compact form
     */
    public String value() {
        return value;
    }

    /** True when both hold the same compact form. */
    @Override
    public boolean equals(Object other) {
        return other instanceof ArgentinaCodigoUnicoDeIdentificacionLaboral that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(ArgentinaCodigoUnicoDeIdentificacionLaboral other) {
        return value.compareTo(other.value);
    }

    /** The {@link #compact(String)} form, without separators. */
    @Override
    public String toString() {
        return value;
    }

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static ErrorKind validateCompact(String s) {
        // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
        ErrorKind shape = checkDigits(s, 11);
        if (shape != null) {
            return shape;
        }
        // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
        // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
        if (!java.util.List.of("20", "23", "24", "27", "30", "33", "34").contains(s.substring(0, 2))) {
            return ErrorKind.STRUCTURE;
        }
        int[] d = digitsOf(s);
        // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
        // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
        int n = 11 - weightedSum(d, new int[] {5, 4, 3, 2, 7, 6, 5, 4, 3, 2}) % 11;
        int check = n == 11 ? 0 : n;
        // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
        // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
        return check != 10 && check == d[10] ? null : ErrorKind.CHECKSUM;
    }

    /** Separators removed; see {@link #compact(String)}. */
    private static String compactUnchecked(String value) {
        return stripSeparators(value);
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

    /** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
    private static String stripSeparators(String value) {
        StringBuilder out = new StringBuilder(value.length());
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            if (c != ' ' && c != '.' && c != '-' && c != '/') {
                out.append(c);
            }
        }
        return out.toString();
    }

    /** True when {@code s} is non-empty and every character is an ASCII digit. */
    private static boolean isDigits(String s) {
        if (s.isEmpty()) {
            return false;
        }
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c < '0' || c > '9') {
                return false;
            }
        }
        return true;
    }

    /**
     * Every character a digit (else {@code CHARACTERS}), and one of the allowed lengths (else
     * {@code LENGTH}); {@code null} when both hold.
     */
    private static ErrorKind checkDigits(String s, int... lengths) {
        if (!isDigits(s)) {
            return ErrorKind.CHARACTERS;
        }
        for (int length : lengths) {
            if (s.length() == length) {
                return null;
            }
        }
        return ErrorKind.LENGTH;
    }

    /** The value of each character of an all-digit string. */
    private static int[] digitsOf(String s) {
        int[] digits = new int[s.length()];
        for (int i = 0; i < s.length(); i++) {
            digits[i] = s.charAt(i) - '0';
        }
        return digits;
    }

    /** The sum of each digit times its weight, over as many digits as both lists have. */
    private static int weightedSum(int[] digits, int[] weights) {
        int sum = 0;
        int n = Math.min(digits.length, weights.length);
        for (int i = 0; i < n; i++) {
            sum += digits[i] * weights[i];
        }
        return sum;
    }
}
