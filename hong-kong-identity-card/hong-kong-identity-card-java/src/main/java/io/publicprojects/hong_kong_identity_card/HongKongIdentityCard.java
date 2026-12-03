package io.publicprojects.hong_kong_identity_card;

import java.util.Objects;
import java.util.Optional;

/**
 * A Hong Kong Identity Card Number (Hong Kong) that has passed validate, held in its compact form,
 * together with the static methods that validate one.
 *
 * <p>One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
 * letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo
 * 11 (10 is A, 11 is 0).
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * HongKongIdentityCard.validate("A123456(3)"); // Optional.empty
 * HongKongIdentityCard.parse("A123456(3)").value(); // "A1234563"
 * }</pre>
 */
public final class HongKongIdentityCard implements Comparable<HongKongIdentityCard> {
    private final String value;

    private HongKongIdentityCard(String value) {
        this.value = value;
    }

    /**
     * Validates a Hong Kong Identity Card Number (Hong Kong). The value is first reduced to
     * its {@link #compact(String)} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
     *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
     *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
     *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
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
     * The identifier as the validator reads it: separators removed (also removes the brackets
     * around the check digit); nothing else is touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link HongKongIdentityCard} stores its result. It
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
    public static HongKongIdentityCard parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new HongKongIdentityCard(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<HongKongIdentityCard> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new HongKongIdentityCard(normalized)) : Optional.empty();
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
        return other instanceof HongKongIdentityCard that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(HongKongIdentityCard other) {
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
        // Only upper-case letters and digits remain once separators and brackets are removed.
        if (!isUpperAlnum(s)) {
            return ErrorKind.CHARACTERS;
        }
        // The number of leading letters: one for most cards, two for some later series.
        int letters = 0;
        while (letters < s.length() && s.charAt(letters) >= 'A' && s.charAt(letters) <= 'Z') {
            letters++;
        }
        char last = s.charAt(s.length() - 1);
        // The layout: one or two letters, then six digits, then the check character (a digit or
        // A for the value 10), so the total length is the letter count plus seven.
        boolean shape = letters >= 1
            && letters <= 2
            && s.length() == letters + 7
            && isDigits(s.substring(letters, letters + 6))
            && ((last >= '0' && last <= '9') || last == 'A');
        // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
        if (!shape) {
            return s.length() >= 8 && s.length() <= 9 ? ErrorKind.STRUCTURE : ErrorKind.LENGTH;
        }
        // Letter values: A is 10 through Z at 35.
        // The checksum always uses two letter slots. With one letter the empty first slot counts
        // as a space, value 36; with two letters both are converted. The character at index
        // letters - 1 is the last letter.
        int[] values = new int[8];
        values[0] = letters == 1 ? 36 : s.charAt(0) - 'A' + 10;
        values[1] = s.charAt(letters - 1) - 'A' + 10;
        // Then the six digits, giving eight values in all.
        System.arraycopy(digitsOf(s.substring(letters, letters + 6)), 0, values, 2, 6);
        // The eight values are weighted 9 down to 2 from the left.
        int sum = weightedSum(values, new int[] {9, 8, 7, 6, 5, 4, 3, 2});
        // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
        // 1 to 9 are written as that digit.
        int n = 11 - sum % 11;
        char expected = n == 11 ? '0' : n == 10 ? 'A' : (char) ('0' + n);
        // The computed character must equal the last character, else Checksum.
        return expected == last ? null : ErrorKind.CHECKSUM;
    }
    private static String compactUnchecked(String value) {
        // Remove the usual separators, then the brackets printed around the check digit, so
        // "A123456(3)" becomes "A1234563".
        return stripSeparators(value).replace("(", "").replace(")", "");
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

    /** True when {@code s} is non-empty and every character is an ASCII digit or upper-case letter. */
    private static boolean isUpperAlnum(String s) {
        if (s.isEmpty()) {
            return false;
        }
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (!((c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z'))) {
                return false;
            }
        }
        return true;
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
