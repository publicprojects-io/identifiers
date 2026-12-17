// ==== al-kuwayt-al-raqm-al-madani
private static ErrorKind validateCompact(String s) {
    // A Civil ID number is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    int[] d = digitsOf(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d[0] < 2 || d[0] > 3) {
        return ErrorKind.STRUCTURE;
    }
    // Map 2 to 1900 and 3 to 2000.
    int century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s.substring(1, 3)), field(s.substring(3, 5)), field(s.substring(5, 7)))) {
        return ErrorKind.DATE;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    int check = 11 - weightedSum(d, new int[] {2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return check < 10 && check == d[11] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("29001150123", ErrorKind.LENGTH);
    expect("190011501239", ErrorKind.STRUCTURE);
    expect("290013501239", ErrorKind.DATE);
    expect("290011501238", ErrorKind.CHECKSUM);
    expect("290011501247", null);
    expect("000000000027", ErrorKind.STRUCTURE);
}
