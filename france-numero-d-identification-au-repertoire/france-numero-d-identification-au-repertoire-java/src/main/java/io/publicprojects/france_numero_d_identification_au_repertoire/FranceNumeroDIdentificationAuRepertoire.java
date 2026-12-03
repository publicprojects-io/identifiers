package io.publicprojects.france_numero_d_identification_au_repertoire;

import java.util.Objects;
import java.util.Optional;

/**
 * A French Social Security Number (NIR) (France) that has passed validate, held in its compact
 * form, together with the static methods that validate one.
 *
 * <p>Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38"); // Optional.empty
 * FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38").value(); // "255081416802538"
 * }</pre>
 */
public final class FranceNumeroDIdentificationAuRepertoire implements Comparable<FranceNumeroDIdentificationAuRepertoire> {
    private final String value;

    private FranceNumeroDIdentificationAuRepertoire(String value) {
        this.value = value;
    }

    /**
     * Validates a French Social Security Number (NIR) (France). The value is first reduced to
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
     * The identifier as the validator reads it: separators removed (also upper-cases nothing;
     * Corsica's 2A and 2B must be upper case); nothing else is touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link FranceNumeroDIdentificationAuRepertoire} stores its result. It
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
    public static FranceNumeroDIdentificationAuRepertoire parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new FranceNumeroDIdentificationAuRepertoire(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<FranceNumeroDIdentificationAuRepertoire> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new FranceNumeroDIdentificationAuRepertoire(normalized)) : Optional.empty();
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
        return other instanceof FranceNumeroDIdentificationAuRepertoire that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(FranceNumeroDIdentificationAuRepertoire other) {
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
        // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
        // including lower case, or an empty string, is a CHARACTERS error.
        if (s.isEmpty()) {
            return ErrorKind.CHARACTERS;
        }
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (!((c >= '0' && c <= '9') || c == 'A' || c == 'B')) {
                return ErrorKind.CHARACTERS;
            }
        }
        // Thirteen-character body plus a two-digit key.
        if (s.length() != 15) {
            return ErrorKind.LENGTH;
        }
        // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
        // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
        // may hold a letter.
        String department = s.substring(5, 7);
        // Everything before and after the department must be digits, and the department itself
        // either two digits or 2A / 2B; a letter anywhere else is a STRUCTURE error.
        if (!isDigits(s.substring(0, 5))
            || !(isDigits(department) || department.equals("2A") || department.equals("2B"))
            || !isDigits(s.substring(7))) {
            return ErrorKind.STRUCTURE;
        }
        // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
        // whole island was department 20), turning the body into a plain 13-digit number.
        String body = s.substring(0, 13).replace("2A", "19").replace("2B", "18");
        // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
        // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is CHECKSUM.
        return 97 - modulo(body, 97) == number(s.substring(13)) ? null : ErrorKind.CHECKSUM;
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

    /** The decimal value of an all-digit string; a value too large for a long saturates. */
    private static long number(String s) {
        long n = 0;
        for (int i = 0; i < s.length(); i++) {
            int d = (s.charAt(i) - '0') & 0xFFFF;
            n = n > (Long.MAX_VALUE - d) / 10 ? Long.MAX_VALUE : n * 10 + d;
        }
        return n;
    }

    /** {@code digits} (an all-digit string) modulo {@code n}, digit by digit, so a long number stays exact. */
    private static int modulo(String digits, int n) {
        int r = 0;
        for (int i = 0; i < digits.length(); i++) {
            r = (r * 10 + (digits.charAt(i) - '0')) % n;
        }
        return r;
    }
}
