// ==== magyarorszag-taj-szam
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    int[] d = digitsOf(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise CHECKSUM.
    return weightedSum(d, new int[] {3, 7, 3, 7, 3, 7, 3, 7}) % 10 == d[8] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksAlternatingThreeSevenWeights() {
    expect("111 111 110", null);
    expect("123 456 788", null);
    expect("111 111 111", ErrorKind.CHECKSUM);
}
