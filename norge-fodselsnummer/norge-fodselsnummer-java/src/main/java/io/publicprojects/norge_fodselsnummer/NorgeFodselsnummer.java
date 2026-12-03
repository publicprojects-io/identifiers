package io.publicprojects.norge_fodselsnummer;

import java.util.Objects;
import java.util.Optional;

/**
 * A Birth Number / 11-digit Personal ID (Norway) that has passed validate, held in its compact
 * form, together with the static methods that validate one.
 *
 * <p>Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3
 * 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10
 * is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first
 * digit of the month. The century comes from the individual number and the year.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * NorgeFodselsnummer.validate("01010750160"); // Optional.empty
 * NorgeFodselsnummer.parse("01010750160").value(); // "01010750160"
 * }</pre>
 */
public final class NorgeFodselsnummer implements Comparable<NorgeFodselsnummer> {
    private final String value;

    private NorgeFodselsnummer(String value) {
        this.value = value;
    }

    /**
     * Validates a Birth Number / 11-digit Personal ID (Norway). The value is first reduced to
     * its {@link #compact(String)} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
     *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
     *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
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
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
     * touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link NorgeFodselsnummer} stores its result. It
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
    public static NorgeFodselsnummer parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new NorgeFodselsnummer(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<NorgeFodselsnummer> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new NorgeFodselsnummer(normalized)) : Optional.empty();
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
        return other instanceof NorgeFodselsnummer that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(NorgeFodselsnummer other) {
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
        // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
        ErrorKind shape = checkDigits(s, 11);
        if (shape != null) {
            return shape;
        }
        // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
        int[] d = digitsOf(s);
        // Positions 1-2 are the day and 3-4 the month of birth.
        int day = field(s.substring(0, 2));
        int month = field(s.substring(2, 4));
        // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
        // to the day; remove it to get the real day.
        if (day > 40) {
            day -= 40;
        }
        // An H-number (a temporary health-care number) adds 40 to the month in the same way.
        if (month > 40) {
            month -= 40;
        }
        // Positions 5-6 are the year within the century.
        int yy = field(s.substring(4, 6));
        // Positions 7-9 are the individual number; its range, together with the year, fixes the
        // century of birth.
        int serial = field(s.substring(6, 9));
        // Allocation rules:
        //   000-499 -> 1900-1999
        //   500-749 with year 54-99 -> 1854-1899
        //   900-999 with year 40-99 -> 1940-1999
        //   500-999 with year 00-39 -> 2000-2039
        // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
        // birth year cannot be determined and the number is reported as DATE.
        int century;
        if (serial < 500) {
            century = 1900;
        } else if (serial < 750 && yy >= 54) {
            century = 1800;
        } else if (serial >= 900 && yy >= 40) {
            century = 1900;
        } else if (yy < 40) {
            century = 2000;
        } else {
            return ErrorKind.DATE;
        }
        // The resulting full date must exist, leap years included (else DATE).
        if (!isCalendarDate(century + yy, month, day)) {
            return ErrorKind.DATE;
        }
        // The first check digit (position 10) covers the nine date and individual digits.
        int k1 = modulus11Check(d, new int[] {3, 7, 6, 1, 8, 9, 4, 5, 2});
        // The second check digit (position 11) covers those nine plus the first check digit.
        int k2 = modulus11Check(d, new int[] {5, 4, 3, 2, 7, 6, 5, 4, 3, 2});
        // Both must match their positions, and neither may be 10, because individual numbers
        // that would produce a two-digit check are skipped when numbers are issued (CHECKSUM).
        if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10) {
            return null;
        }
        return ErrorKind.CHECKSUM;
    }
    /**
     * Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is written as
     * 0. A result of 10 is kept as 10 so it can be rejected by the caller.
     */
    private static int modulus11Check(int[] d, int[] weights) {
        int n = 11 - weightedSum(d, weights) % 11;
        return n == 11 ? 0 : n;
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

    /** The decimal value of an all-digit string; a value too large for a long saturates. */
    private static long number(String s) {
        long n = 0;
        for (int i = 0; i < s.length(); i++) {
            int d = (s.charAt(i) - '0') & 0xFFFF;
            n = n > (Long.MAX_VALUE - d) / 10 ? Long.MAX_VALUE : n * 10 + d;
        }
        return n;
    }

    /** The decimal value of a short all-digit field (a day, a month, a year). */
    private static int field(String s) {
        return (int) Math.min(number(s), Integer.MAX_VALUE);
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
}
