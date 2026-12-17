// ==== osterreich-sozialversicherungsnummer
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    int[] d = digitsOf(s);
    // Serial numbers never start with 0 (STRUCTURE).
    if (d[0] == 0) {
        return ErrorKind.STRUCTURE;
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else DATE).
    if (!isMonthDay(field(s.substring(6, 8)), field(s.substring(4, 6)))) {
        return ErrorKind.DATE;
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    int remainder = weightedSum(d, new int[] {3, 7, 9, 0, 5, 8, 4, 2, 1, 6}) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are CHECKSUM.
    return remainder != 10 && remainder == d[3] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0237010180", ErrorKind.STRUCTURE);
}
