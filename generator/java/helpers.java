// Private helper snippets for the Java packages, the Java twins of ../helpers.rs and ../ts/helpers.ts.
// The generator copies into each package only the snippets its validator uses (and their
// dependencies), as private static methods of the identifier class, so every package is
// self-contained and shares no code.
// Format: "// ---- name: dep dep ..." then the snippet.
//
// Every helper gives the same result as its Rust twin for every input, including non-ASCII
// input: the character tests below match ASCII only, as the Rust byte tests do. Java strings
// are UTF-16 like JavaScript's, so a validator that has already checked for ASCII can use
// s.length() where Rust uses s.len().

// ---- stripSeparators:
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

// ---- isDigits:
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

// ---- isUpper:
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

// ---- isUpperAlnum:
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

// ---- checkDigits: isDigits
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

// ---- digitsOf:
/** The value of each character of an all-digit string. */
private static int[] digitsOf(String s) {
    int[] digits = new int[s.length()];
    for (int i = 0; i < s.length(); i++) {
        digits[i] = s.charAt(i) - '0';
    }
    return digits;
}

// ---- number:
/** The decimal value of an all-digit string; a value too large for a long saturates. */
private static long number(String s) {
    long n = 0;
    for (int i = 0; i < s.length(); i++) {
        int d = (s.charAt(i) - '0') & 0xFFFF;
        n = n > (Long.MAX_VALUE - d) / 10 ? Long.MAX_VALUE : n * 10 + d;
    }
    return n;
}

// ---- field: number
/** The decimal value of a short all-digit field (a day, a month, a year). */
private static int field(String s) {
    return (int) Math.min(number(s), Integer.MAX_VALUE);
}

// ---- weightedSum:
/** The sum of each digit times its weight, over as many digits as both lists have. */
private static int weightedSum(int[] digits, int[] weights) {
    int sum = 0;
    int n = Math.min(digits.length, weights.length);
    for (int i = 0; i < n; i++) {
        sum += digits[i] * weights[i];
    }
    return sum;
}

// ---- modulo:
/** {@code digits} (an all-digit string) modulo {@code n}, digit by digit, so a long number stays exact. */
private static int modulo(String digits, int n) {
    int r = 0;
    for (int i = 0; i < digits.length(); i++) {
        r = (r * 10 + (digits.charAt(i) - '0')) % n;
    }
    return r;
}

// ---- luhnValid: isDigits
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

// ---- verhoeffValid: isDigits
/** True when {@code digits} (check digit last) passes the Verhoeff check. */
private static boolean verhoeffValid(String digits) {
    int[][] d = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
        {2, 3, 4, 0, 1, 7, 8, 9, 5, 6},
        {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
        {4, 0, 1, 2, 3, 9, 5, 6, 7, 8},
        {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
        {6, 5, 9, 8, 7, 1, 0, 4, 3, 2},
        {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
        {8, 7, 6, 5, 9, 3, 2, 1, 0, 4},
        {9, 8, 7, 6, 5, 4, 3, 2, 1, 0},
    };
    int[][] p = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
        {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
        {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
        {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
        {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
        {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
        {7, 0, 4, 6, 9, 1, 3, 2, 5, 8},
    };
    if (!isDigits(digits)) {
        return false;
    }
    int c = 0;
    for (int i = 0; i < digits.length(); i++) {
        c = d[c][p[i % 8][digits.charAt(digits.length() - 1 - i) - '0']];
    }
    return c == 0;
}

// ---- isCalendarDate:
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

// ---- isMonthDay: isCalendarDate
/**
 * True when month and day could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known.
 */
private static boolean isMonthDay(int month, int day) {
    return isCalendarDate(2000, month, day);
}
