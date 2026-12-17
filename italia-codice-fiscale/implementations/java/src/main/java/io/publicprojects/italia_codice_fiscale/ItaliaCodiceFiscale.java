package io.publicprojects.italia_codice_fiscale;

import java.util.Objects;
import java.util.Optional;

/**
 * A Italian Fiscal Code (CF) (Italy) that has passed validate, held in its compact form, together
 * with the static methods that validate one.
 *
 * <p>Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
 * day (plus 40 for a woman), the place code, and a check letter from the odd and even position
 * tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back
 * before the date is checked.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * ItaliaCodiceFiscale.validate("RSSMRA85T10A562S"); // Optional.empty
 * ItaliaCodiceFiscale.parse("RSSMRA85T10A562S").value(); // "RSSMRA85T10A562S"
 * }</pre>
 */
public final class ItaliaCodiceFiscale implements Comparable<ItaliaCodiceFiscale> {
    private final String value;

    private ItaliaCodiceFiscale(String value) {
        this.value = value;
    }

    /**
     * Validates a Italian Fiscal Code (CF) (Italy). The value is first reduced to
     * its {@link #compact(String)} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
     *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
     *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
     *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
     *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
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
     * The identifier as the validator reads it: separators removed (removes spaces only); nothing
     * else is touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link ItaliaCodiceFiscale} stores its result. It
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
    public static ItaliaCodiceFiscale parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new ItaliaCodiceFiscale(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<ItaliaCodiceFiscale> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new ItaliaCodiceFiscale(normalized)) : Optional.empty();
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
        return other instanceof ItaliaCodiceFiscale that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(ItaliaCodiceFiscale other) {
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

    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    private static final String OMOCODIA = "LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    private static final String MONTHS = "ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    private static final int[] ODD = {
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    };
    private static ErrorKind validateCompact(String s) {
        // Only digits and upper-case letters may appear (else CHARACTERS).
        if (!isUpperAlnum(s)) {
            return ErrorKind.CHARACTERS;
        }
        // Always sixteen characters (else LENGTH).
        if (s.length() != 16) {
            return ErrorKind.LENGTH;
        }
        // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
        // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
        // A letter where a number belongs, or vice versa, is a STRUCTURE error.
        boolean shape = isUpper(s.substring(0, 6))
            && numeric(s.charAt(6))
            && numeric(s.charAt(7))
            && isUpperChar(s.charAt(8))
            && numeric(s.charAt(9))
            && numeric(s.charAt(10))
            && isUpperChar(s.charAt(11))
            && numeric(s.charAt(12))
            && numeric(s.charAt(13))
            && numeric(s.charAt(14))
            && isUpperChar(s.charAt(15));
        if (!shape) {
            return ErrorKind.STRUCTURE;
        }
        // Position 9 must be one of the twelve month letters; any other letter is DATE.
        int month = MONTHS.indexOf(s.charAt(8));
        if (month < 0) {
            return ErrorKind.DATE;
        }
        // Positions 10-11 are the day of birth.
        int day = digit(s.charAt(9)) * 10 + digit(s.charAt(10));
        // Women have 40 added to the day (41-71); remove it to get the real day.
        if (day > 40) {
            day -= 40;
        }
        // The year in positions 7-8 has no century, so the month (index + 1) and day only need
        // to exist in some year, 29 February included (else DATE).
        if (!isMonthDay(month + 1, day)) {
            return ErrorKind.DATE;
        }
        // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
        // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
        // check is computed on the characters as written, omocodia letters included.
        int sum = 0;
        for (int i = 0; i < 15; i++) {
            char c = s.charAt(i);
            // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
            int value = c >= '0' && c <= '9' ? c - '0' : c - 'A';
            sum += i % 2 == 0 ? ODD[value] : value;
        }
        // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
        return s.charAt(15) - 'A' == sum % 26 ? null : ErrorKind.CHECKSUM;
    }
    /** True for an ASCII upper-case letter. */
    private static boolean isUpperChar(char c) {
        return c >= 'A' && c <= 'Z';
    }
    /** A "numeric" position holds a digit or, after omocodia, its replacement letter. */
    private static boolean numeric(char c) {
        return (c >= '0' && c <= '9') || OMOCODIA.indexOf(c) >= 0;
    }
    /** Read a numeric position back as its digit, undoing any omocodia replacement. */
    private static int digit(char c) {
        int i = OMOCODIA.indexOf(c);
        return i >= 0 ? i : c - '0';
    }
    /** Spaces removed; see {@link #compact(String)}. */
    private static String compactUnchecked(String value) {
        // Only spaces are removed; letters are not re-cased, so lower case is reported later.
        return value.replace(" ", "");
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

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

    /** True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
    private static boolean isCalendarDate(int year, int month, int day) {
        boolean leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
        int last = switch (month) {
            case 1, 3, 5, 7, 8, 10, 12 -> 31;
            case 4, 6, 9, 11 -> 30;
            case 2 -> leap ? 29 : 28;
            default -> 0;
        };
        return day >= 1 && day <= last;
    }

    /**
     * True when month and day could be a real day in some year: February allows 29, because the
     * century of a two-digit year is not always known.
     */
    private static boolean isMonthDay(int month, int day) {
        return isCalendarDate(2000, month, day);
    }
}
