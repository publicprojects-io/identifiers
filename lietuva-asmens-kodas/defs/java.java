// ==== lietuva-asmens-kodas
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    int[] d = digitsOf(s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (STRUCTURE).
    if (d[0] < 1 || d[0] > 6) {
        return ErrorKind.STRUCTURE;
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    int century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else DATE).
    if (!isCalendarDate(century + field(s.substring(1, 3)), field(s.substring(3, 5)),
            field(s.substring(5, 7)))) {
        return ErrorKind.DATE;
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    int check = weightedSum(d, new int[] {1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10) {
        check = weightedSum(d, new int[] {3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check == 10) {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise CHECKSUM.
    return check == d[10] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("03309240064", ErrorKind.STRUCTURE);
    expect("33319240064", ErrorKind.DATE);
    expect("13309240064", ErrorKind.CHECKSUM);
}
