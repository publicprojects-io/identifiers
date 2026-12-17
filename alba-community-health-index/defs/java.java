// ==== alba-community-health-index
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly ten of them (else LENGTH).
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as DATE.
    if (!isMonthDay(field(s.substring(2, 4)), field(s.substring(0, 2)))) {
        return ErrorKind.DATE;
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    int[] d = digitsOf(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    int remainder = weightedSum(d, new int[] {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // 11 minus the remainder, with 11 written as 0.
    int check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are CHECKSUM.
    if (check == 10 || check != d[9]) {
        return ErrorKind.CHECKSUM;
    }
    // Date and check digit are both valid.
    return null;
}
// TESTS
@Test
void rejectsWrongCheckAndBadDate() {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", ErrorKind.CHECKSUM);
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", ErrorKind.DATE);
    // Nine digits is one short of the required ten.
    expect("010101001", ErrorKind.LENGTH);
}
