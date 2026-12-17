// ==== mexico-clave-unica-de-registro-de-poblacion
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
// TESTS
@Test
void coversWorkedCases() {
    expect("GODE561231HDFRRN0", ErrorKind.LENGTH);
    expect("0ODE561231HDFRRN00", ErrorKind.STRUCTURE);
    expect("GODE560231HDFRRN00", ErrorKind.DATE);
    expect("AODE561231HDFRRN00", ErrorKind.CHECKSUM);
}

@Test
void checksSexLetterAndEnye() {
    expect("GODE560229XDFRRN04", null);
    expect("GODE561231\u00d1DFRRN00", ErrorKind.STRUCTURE);
    expect("GODE561231ZDFRRN00", ErrorKind.STRUCTURE);
}
