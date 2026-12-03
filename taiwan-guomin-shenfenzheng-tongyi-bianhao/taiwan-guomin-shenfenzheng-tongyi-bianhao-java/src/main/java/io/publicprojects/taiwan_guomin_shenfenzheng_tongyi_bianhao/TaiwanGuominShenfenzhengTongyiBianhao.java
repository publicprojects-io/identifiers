package io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao;

import java.util.Objects;
import java.util.Optional;

/**
 * A National Identification Card Number (Taiwan) that has passed validate, held in its compact
 * form, together with the static methods that validate one.
 *
 * <p>A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * TaiwanGuominShenfenzhengTongyiBianhao.validate("A123456789"); // Optional.empty
 * TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789").value(); // "A123456789"
 * }</pre>
 */
public final class TaiwanGuominShenfenzhengTongyiBianhao implements Comparable<TaiwanGuominShenfenzhengTongyiBianhao> {
    private final String value;

    private TaiwanGuominShenfenzhengTongyiBianhao(String value) {
        this.value = value;
    }

    /**
     * Validates a National Identification Card Number (Taiwan). The value is first reduced to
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
     * <p>{@link #validate(String)} calls this first, and {@link TaiwanGuominShenfenzhengTongyiBianhao} stores its result. It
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
    public static TaiwanGuominShenfenzhengTongyiBianhao parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new TaiwanGuominShenfenzhengTongyiBianhao(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<TaiwanGuominShenfenzhengTongyiBianhao> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new TaiwanGuominShenfenzhengTongyiBianhao(normalized)) : Optional.empty();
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
        return other instanceof TaiwanGuominShenfenzhengTongyiBianhao that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(TaiwanGuominShenfenzhengTongyiBianhao other) {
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
        // Only upper-case letters and digits occur; anything else is Characters.
        if (!isUpperAlnum(s)) {
            return ErrorKind.CHARACTERS;
        }
        // One letter and nine digits: ten characters.
        if (s.length() != 10) {
            return ErrorKind.LENGTH;
        }
        // Position 1 is the letter of the city or county of first registration. Position 2 is the
        // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
        // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
        char sex = s.charAt(1);
        boolean sexOk = sex == '1' || sex == '2' || sex == '8' || sex == '9';
        if (!isUpper(s.substring(0, 1)) || !sexOk || !isDigits(s.substring(1))) {
            return ErrorKind.STRUCTURE;
        }
        // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
        // and sit out of alphabetical order, I=34 and O=35).
        String letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
        // The two-digit code for the first letter (its index in that order plus 10).
        int code = Math.max(letters.indexOf(s.charAt(0)), 0) + 10;
        // The nine digits after the letter: sex digit, seven serial digits, check digit.
        int[] d = digitsOf(s.substring(1));
        // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
        // eight digits, and 1 to the check digit d[8].
        int sum = code / 10 + code % 10 * 9 + weightedSum(d, new int[] {8, 7, 6, 5, 4, 3, 2, 1}) + d[8];
        // The total must be a multiple of 10, else Checksum.
        return sum % 10 == 0 ? null : ErrorKind.CHECKSUM;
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

    /** True when {@code s} is non-empty and every character is an ASCII upper-case letter. */
    private static boolean isUpper(String s) {
        if (s.isEmpty()) {
            return false;
        }
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c < 'A' || c > 'Z') {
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
