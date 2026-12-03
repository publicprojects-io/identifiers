package io.publicprojects.sverige_personnummer;

import java.util.Objects;
import java.util.Optional;

/**
 * A Personal Identity Number (Sweden) that has passed validate, held in its compact form, together
 * with the static methods that validate one.
 *
 * <p>Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
 * form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that
 * marks someone aged 100 or more is a separator here.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * SverigePersonnummer.validate("811218-9876"); // Optional.empty
 * SverigePersonnummer.parse("811218-9876").value(); // "8112189876"
 * }</pre>
 */
public final class SverigePersonnummer implements Comparable<SverigePersonnummer> {
    private final String value;

    private SverigePersonnummer(String value) {
        this.value = value;
    }

    /**
     * Validates a Personal Identity Number (Sweden). The value is first reduced to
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
     * The identifier as the validator reads it: separators removed (also removes "+"); nothing else
     * is touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link SverigePersonnummer} stores its result. It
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
    public static SverigePersonnummer parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new SverigePersonnummer(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<SverigePersonnummer> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new SverigePersonnummer(normalized)) : Optional.empty();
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
        return other instanceof SverigePersonnummer that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(SverigePersonnummer other) {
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
        // Only digits (else CHARACTERS), ten or twelve of them (else LENGTH).
        ErrorKind shape = checkDigits(s, 10, 12);
        if (shape != null) {
            return shape;
        }
        // The twelve-digit form only adds the two century digits in front, so dropping them gives
        // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
        String ten = s.length() == 12 ? s.substring(2) : s;
        // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
        int mm = field(ten.substring(2, 4));
        int dd = field(ten.substring(4, 6));
        // A samordningsnummer (coordination number, for people not registered as residents)
        // adds 60 to the day of birth; subtract it to recover the real day.
        if (dd > 60) {
            dd -= 60;
        }
        // With a four-digit year the full calendar date can be checked, leap years included.
        // With only YY the century is unknown, so just the month and day ranges are checked.
        boolean dateOk = s.length() == 12
            ? isCalendarDate(field(s.substring(0, 4)), mm, dd)
            : mm >= 1 && mm <= 12 && dd >= 1 && dd <= 31;
        // An impossible date is reported as DATE.
        if (!dateOk) {
            return ErrorKind.DATE;
        }
        // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
        // ten digits; the century digits of the long form are not part of it.
        return luhnValid(ten) ? null : ErrorKind.CHECKSUM;
    }
    /** Separators and "+" removed; see {@link #compact(String)}. */
    private static String compactUnchecked(String value) {
        // Remove the usual separators, and also "+", which in the printed form replaces "-" for
        // people aged 100 or more and so carries no information the digits need.
        return stripSeparators(value).replace("+", "");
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

    /** True when {@code digits} (check digit last) passes the Luhn check (ISO/IEC 7812-1). */
    private static boolean luhnValid(String digits) {
        if (!isDigits(digits)) {
            return false;
        }
        int sum = 0;
        for (int i = 0; i < digits.length(); i++) {
            int d = digits.charAt(digits.length() - 1 - i) - '0';
            if (i % 2 == 1) {
                d *= 2;
                if (d > 9) {
                    d -= 9;
                }
            }
            sum += d;
        }
        return sum % 10 == 0;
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
