package io.publicprojects.costa_rica_cedula_de_identidad;

import java.util.Objects;
import java.util.Optional;

/**
 * A Identity Card Number (Costa Rica) that has passed validate, held in its compact form, together
 * with the static methods that validate one.
 *
 * <p>A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
 * Written with dashes, each part is checked; written as one number, nine digits (or ten with a
 * leading zero) are required. There is no check digit.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * CostaRicaCedulaDeIdentidad.validate("1-0613-0584"); // Optional.empty
 * CostaRicaCedulaDeIdentidad.parse("1-0613-0584").value(); // "106130584"
 * }</pre>
 */
public final class CostaRicaCedulaDeIdentidad implements Comparable<CostaRicaCedulaDeIdentidad> {
    private final String value;

    private CostaRicaCedulaDeIdentidad(String value) {
        this.value = value;
    }

    /**
     * Validates a Identity Card Number (Costa Rica). The value is first reduced to
     * its {@link #compact(String)} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
     *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
     *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
     *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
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
     * The identifier as the validator reads it: separators removed (keeps nothing but digits; the
     * written form P-TTTT-AAAA is checked part by part); nothing else is touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link CostaRicaCedulaDeIdentidad} stores its result. It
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
    public static CostaRicaCedulaDeIdentidad parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new CostaRicaCedulaDeIdentidad(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<CostaRicaCedulaDeIdentidad> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new CostaRicaCedulaDeIdentidad(normalized)) : Optional.empty();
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
        return other instanceof CostaRicaCedulaDeIdentidad that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(CostaRicaCedulaDeIdentidad other) {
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
        // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
        // (else Length).
        ErrorKind shape = checkDigits(s, 9, 10);
        if (shape != null) {
            return shape;
        }
        // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
        // with 0 has no place for its extra digit, so it is a Structure error.
        String t = s;
        if (t.length() == 10) {
            if (!t.startsWith("0")) {
                return ErrorKind.STRUCTURE;
            }
            t = t.substring(1);
        }
        // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
        // is no check digit to apply.
        return t.startsWith("0") ? ErrorKind.STRUCTURE : null;
    }
    /**
     * True when {@code c} is white space as Rust's char::is_whitespace defines it (the Unicode
     * White_Space set). This differs from Character.isWhitespace: Rust also counts U+0085 and the
     * no-break spaces, and does not count U+001C to U+001F. Every such character is in the BMP.
     */
    private static boolean isRustWhitespace(char c) {
        return (c >= '\t' && c <= '\r') || c == ' ' || c == '\u0085' || c == '\u00a0' || c == '\u1680'
            || (c >= '\u2000' && c <= '\u200a') || c == '\u2028' || c == '\u2029' || c == '\u202f'
            || c == '\u205f' || c == '\u3000';
    }
    private static String compactUnchecked(String value) {
        // Trim white space as Rust's str::trim does (the Unicode White_Space set).
        int start = 0;
        int end = value.length();
        while (start < end && isRustWhitespace(value.charAt(start))) {
            start++;
        }
        while (end > start && isRustWhitespace(value.charAt(end - 1))) {
            end--;
        }
        // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout
        // (a limit of -1 keeps empty parts, as Rust's split does).
        String[] parts = value.substring(start, end).split("-", -1);
        // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
        // at most four digits each (the leading zeros are often omitted when written).
        if (parts.length == 3 && isDigits(parts[0]) && isDigits(parts[1]) && isDigits(parts[2])
                && parts[0].length() == 1 && parts[1].length() <= 4 && parts[2].length() <= 4) {
            // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
            return parts[0] + "0".repeat(4 - parts[1].length()) + parts[1]
                + "0".repeat(4 - parts[2].length()) + parts[2];
        }
        // Any other written form: just remove separators and let validateCompact judge it.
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
}
