// ==== belgique-numero-de-registre-national
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    int month = field(s.substring(2, 4));
    int day = field(s.substring(4, 6));
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a DATE error.
    if (month > 12 && !(month >= 20 && month <= 32) && !(month >= 40 && month <= 52)) {
        return ErrorKind.DATE;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) {
        return ErrorKind.DATE;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a STRUCTURE error rather than a date or checksum problem.
    if (field(s.substring(6, 9)) == 0) {
        return ErrorKind.STRUCTURE;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    long check = number(s.substring(9));
    long base = number(s.substring(0, 9));
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a CHECKSUM error.
    if (check == expectedCheck(base) || check == expectedCheck(2_000_000_000L + base)) {
        return null;
    }
    return ErrorKind.CHECKSUM;
}
/** The check is 97 minus the protected number modulo 97, so it runs from 01 to 97. */
private static long expectedCheck(long n) {
    return 97 - (n % 97);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("20.01.01-001.37", null);
}

@Test
void checksCenturyBisMonthsAndSerial() {
    expect("00.01.01-001.05", null);
    expect("85.27.30-033.71", null);
    expect("85.47.30-033.17", null);
    expect("85.00.00-001.38", null);
    expect("85.13.01-001.00", ErrorKind.DATE);
    expect("85.07.30-000.61", ErrorKind.STRUCTURE);
    expect("85.07.30-033.29", ErrorKind.CHECKSUM);
}
