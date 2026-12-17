// ==== portugal-numero-de-identificacao-fiscal
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    int[] d = digitsOf(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    int check = 11 - weightedSum(d, new int[] {9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise CHECKSUM.
    return (check >= 10 ? 0 : check) == d[8] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksTenAndElevenMapToZero() {
    expect("123456789", null);
    expect("200000080", null);
    expect("200000020", null);
    expect("123456780", ErrorKind.CHECKSUM);
}
