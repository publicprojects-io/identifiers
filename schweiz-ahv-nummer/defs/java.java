// ==== schweiz-ahv-nummer
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (STRUCTURE).
    if (!s.startsWith("756")) {
        return ErrorKind.STRUCTURE;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    int[] d = digitsOf(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    int sum = 0;
    for (int i = 0; i < 12; i++) {
        sum += d[i] * (i % 2 == 0 ? 1 : 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is CHECKSUM.
    return (10 - sum % 10) % 10 == d[12] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksCountryPrefixAndEan13() {
    expect("756.9217.0706.00", null);
    expect("755.9217.0769.85", ErrorKind.STRUCTURE);
    expect("756.9217.0769.84", ErrorKind.CHECKSUM);
}
