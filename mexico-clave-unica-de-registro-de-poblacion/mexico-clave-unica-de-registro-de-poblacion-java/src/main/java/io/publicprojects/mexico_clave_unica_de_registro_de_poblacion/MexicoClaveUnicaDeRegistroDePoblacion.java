package io.publicprojects.mexico_clave_unica_de_registro_de_poblacion;

import java.util.Objects;
import java.util.Optional;

/**
 * A Unique Population Registry Code (CURP) (Mexico) that has passed validate, held in its compact
 * form, together with the static methods that validate one.
 *
 * <p>Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
 *
 * <p>The constructor is private: the only ways to make a value are {@link #parse(String)} and
 * {@link #tryParse(String)}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{@code
 * MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00"); // Optional.empty
 * MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00").value(); // "GODE561231HDFRRN00"
 * }</pre>
 */
public final class MexicoClaveUnicaDeRegistroDePoblacion implements Comparable<MexicoClaveUnicaDeRegistroDePoblacion> {
    private final String value;

    private MexicoClaveUnicaDeRegistroDePoblacion(String value) {
        this.value = value;
    }

    /**
     * Validates a Unique Population Registry Code (CURP) (Mexico). The value is first reduced to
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
     * The identifier as the validator reads it: separators removed (none; the value is taken
     * exactly as given); nothing else is touched.
     *
     * <p>{@link #validate(String)} calls this first, and {@link MexicoClaveUnicaDeRegistroDePoblacion} stores its result. It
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
    public static MexicoClaveUnicaDeRegistroDePoblacion parse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {
            throw new IdentifierException(error);
        }
        return new MexicoClaveUnicaDeRegistroDePoblacion(normalized);
    }

    /**
     * Like {@link #parse(String)}, but returns an empty {@code Optional} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {@code value} is null
     */
    public static Optional<MexicoClaveUnicaDeRegistroDePoblacion> tryParse(String value) {
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new MexicoClaveUnicaDeRegistroDePoblacion(normalized)) : Optional.empty();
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
        return other instanceof MexicoClaveUnicaDeRegistroDePoblacion that && value.equals(that.value);
    }

    @Override
    public int hashCode() {
        return value.hashCode();
    }

    /** Orders by the compact form. */
    @Override
    public int compareTo(MexicoClaveUnicaDeRegistroDePoblacion other) {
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
        // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
        // else (lower case, spaces, punctuation) is Characters.
        if (s.isEmpty() || !s.codePoints().allMatch(c -> (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || c == 'Ñ')) {
            return ErrorKind.CHARACTERS;
        }
        // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
        if (s.codePointCount(0, s.length()) != 18) {
            return ErrorKind.LENGTH;
        }
        // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
        // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
        if (s.indexOf('Ñ') >= 0) {
            return ErrorKind.STRUCTURE;
        }
        // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
        // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
        // consonants of the names (five letters together), 17 a digit or letter that tells apart
        // people with the same data (and marks the century), 18 the check digit.
        char sex = s.charAt(10);
        boolean shape = isUpper(s.substring(0, 4))
            && isDigits(s.substring(4, 10))
            && (sex == 'H' || sex == 'M' || sex == 'X')
            && isUpper(s.substring(11, 16))
            && isUpperAlnum(s.substring(16, 17))
            && isDigits(s.substring(17, 18));
        // A character of the right kind in the wrong place is Structure.
        if (!shape) {
            return ErrorKind.STRUCTURE;
        }
        // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
        // here, so 29 February is accepted for any year; an impossible day is Date.
        if (!isMonthDay(field(s.substring(6, 8)), field(s.substring(8, 10)))) {
            return ErrorKind.DATE;
        }
        // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
        // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
        // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
        int sum = 0;
        for (int i = 0; i < 17; i++) {
            sum += curpValue(s.charAt(i)) * (18 - i);
        }
        // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
        return (10 - sum % 10) % 10 == s.charAt(17) - '0' ? null : ErrorKind.CHECKSUM;
    }
    /** The value of a CURP character (a digit or an ASCII upper-case letter) in the checksum alphabet. */
    private static int curpValue(char c) {
        if (c >= '0' && c <= '9') {
            return c - '0';
        }
        if (c >= 'A' && c <= 'N') {
            return c - 'A' + 10;
        }
        return c - 'A' + 11;
    }
    private static String compactUnchecked(String value) {
        // A CURP has no separators to strip, so the value is used exactly as given.
        return value;
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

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

    /**
     * True when month and day could be a real day in some year: February allows 29, because the
     * century of a two-digit year is not always known.
     */
    private static boolean isMonthDay(int month, int day) {
        return isCalendarDate(2000, month, day);
    }
}
