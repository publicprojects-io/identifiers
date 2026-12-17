package io.publicprojects.mongol_registriin_dugaar;

import java.util.Objects;
import java.util.Optional;

/**
 * A Civil Registration Number (Mongolia) that has passed validate, held in its compact form,
 * together with the static methods that validate one.
 *
 * <p>Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
 * date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd
 * male, even female) and a control digit whose algorithm is not published.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * MongolRegistriinDugaar.validate("\u0423\u041190010112"); // Optional.empty
 * MongolRegistriinDugaar.parse("\u0423\u041190010112").value(); // "\u0423\u041190010112"
 * }</pre>
 */
public final class MongolRegistriinDugaar implements Comparable<MongolRegistriinDugaar> {
    private final String value;

    private MongolRegistriinDugaar(String value) {
        this.value = value;
    }

    /**
     * Validates a Civil Registration Number (Mongolia). The value is first reduced to
     * its {@link #compact(String)} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
     *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
     *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
     *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
     *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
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
     * <p>{@link #validate(String)} calls this first, and {@link MongolRegistriinDugaar} stores its result. It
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
    public static MongolRegistriinDugaar parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new MongolRegistriinDugaar(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<MongolRegistriinDugaar> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new MongolRegistriinDugaar(normalized)) : Optional.empty();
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
        return other instanceof MongolRegistriinDugaar that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(MongolRegistriinDugaar other) {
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

    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    private static final String LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    /** True when the code point is one of the 35 Mongolian Cyrillic upper-case letters. */
    private static boolean letter(int c) {
        return LETTERS.indexOf(c) >= 0;
    }
    /** True when the code point is an ASCII digit. */
    private static boolean asciiDigit(int c) {
        return c >= '0' && c <= '9';
    }
    private static ErrorKind validateCompact(String s) {
        int[] chars = s.codePoints().toArray();
        // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
        // fails too); anything else is Characters.
        if (chars.length == 0) {
            return ErrorKind.CHARACTERS;
        }
        for (int c : chars) {
            if (!(asciiDigit(c) || letter(c))) {
                return ErrorKind.CHARACTERS;
            }
        }
        // Two letters and eight digits: ten characters (not bytes), else Length.
        if (chars.length != 10) {
            return ErrorKind.LENGTH;
        }
        // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
        boolean shape = letter(chars[0]) && letter(chars[1]);
        for (int i = 2; i < 10; i++) {
            shape = shape && asciiDigit(chars[i]);
        }
        if (!shape) {
            return ErrorKind.STRUCTURE;
        }
        // The eight digits, now ASCII, so byte positions are character positions.
        String d = new String(chars, 2, 8);
        // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
        int month = field(d.substring(2, 4));
        int year;
        if (month > 20) {
            year = 2000 + field(d.substring(0, 2));
            month -= 20;
        } else {
            year = 1900 + field(d.substring(0, 2));
        }
        // The birth date must be a real day, else Date. The control digit is not checked.
        return isCalendarDate(year, month, field(d.substring(4, 6))) ? null : ErrorKind.DATE;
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
