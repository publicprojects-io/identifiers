// ==== italia-codice-fiscale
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
// TESTS
@Test
void coversWorkedCases() {
    expect("RSSMRA62B25E205I", null);
    expect("RSSMRA62B25E205Y", ErrorKind.CHECKSUM);
}

@Test
void checksFemaleDayAndOmocodia() {
    expect("RSSMRA85T50A562W", null);
    expect("RSSMRA85T10A56NH", null);
    expect("RSSMRA85G10A562S", ErrorKind.DATE);
    expect("RSSMRA85B70A562S", ErrorKind.DATE);
    expect("RSSMRA85T101562S", ErrorKind.STRUCTURE);
}
