// ==== polska-numer-identyfikacji-podatkowej
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    int[] d = digitsOf(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    int remainder = weightedSum(d, new int[] {6, 5, 7, 2, 3, 4, 5, 6, 7}) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is CHECKSUM.
    return remainder != 10 && remainder == d[9] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0234563218", ErrorKind.CHECKSUM);
}
