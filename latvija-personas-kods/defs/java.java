// ==== latvija-personas-kods
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (s.startsWith("32")) {
        return null;
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    int[] d = digitsOf(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is STRUCTURE.
    if (d[6] > 2) {
        return ErrorKind.STRUCTURE;
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    int century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else DATE).
    if (!isCalendarDate(century + field(s.substring(4, 6)), field(s.substring(2, 4)),
            field(s.substring(0, 2)))) {
        return ErrorKind.DATE;
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    int sum = weightedSum(d, new int[] {1, 6, 3, 7, 9, 10, 5, 8, 4, 2});
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the floor modulo is just
    // safe.
    int check = Math.floorMod(1101 - sum, 11) % 10;
    // The eleventh digit must match; otherwise CHECKSUM.
    return check == d[10] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksModernPrefixAndLegacyCentury() {
    expect("32009999999", null);
    expect("290200-20017", null);
    expect("290200-00017", ErrorKind.DATE);
    expect("161175-39997", ErrorKind.STRUCTURE);
    expect("161175-19998", ErrorKind.CHECKSUM);
}
