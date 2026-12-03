package io.publicprojects.united_kingdom_national_insurance_number;

import java.util.Objects;
import java.util.Optional;

/**
 * A National Insurance Number (NINO) (United Kingdom) that has passed validate, held in its compact
 * form, together with the static methods that validate one.
 *
 * <p>Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
 * rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes
 * BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * UnitedKingdomNationalInsuranceNumber.validate("AB 12 34 56 C"); // Optional.empty
 * UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C").value(); // "AB123456C"
 * }</pre>
 */
public final class UnitedKingdomNationalInsuranceNumber implements Comparable<UnitedKingdomNationalInsuranceNumber> {
    private final String value;

    private UnitedKingdomNationalInsuranceNumber(String value) {
        this.value = value;
    }

    /**
     * Validates a National Insurance Number (NINO) (United Kingdom). The value is first reduced to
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
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
     * touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link UnitedKingdomNationalInsuranceNumber} stores its result. It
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
    public static UnitedKingdomNationalInsuranceNumber parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new UnitedKingdomNationalInsuranceNumber(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<UnitedKingdomNationalInsuranceNumber> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new UnitedKingdomNationalInsuranceNumber(normalized)) : Optional.empty();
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
        return other instanceof UnitedKingdomNationalInsuranceNumber that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(UnitedKingdomNationalInsuranceNumber other) {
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
        // Only digits and upper-case letters may appear (else CHARACTERS).
        if (!isUpperAlnum(s)) {
            return ErrorKind.CHARACTERS;
        }
        // Two prefix letters, six digits and one suffix letter: nine characters (else LENGTH).
        if (s.length() != 9) {
            return ErrorKind.LENGTH;
        }
        // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
        // digits. Position 9: the suffix A, B, C or D.
        boolean shape = firstOk(s.charAt(0))
            && firstOk(s.charAt(1))
            && s.charAt(1) != 'O'
            && isDigits(s.substring(2, 8))
            && s.charAt(8) >= 'A'
            && s.charAt(8) <= 'D';
        // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
        // (the last is used for temporary numbers). A bad shape or one of these is STRUCTURE.
        if (!shape || java.util.List.of("BG", "GB", "KN", "NK", "NT", "TN", "ZZ").contains(s.substring(0, 2))) {
            return ErrorKind.STRUCTURE;
        }
        // There is no check digit, so the shape is all that can be verified.
        return null;
    }
    /**
     * A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are never
     * used because they are easily misread.
     */
    private static boolean firstOk(char c) {
        return c >= 'A' && c <= 'Z' && "DFIQUV".indexOf(c) < 0;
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
}
