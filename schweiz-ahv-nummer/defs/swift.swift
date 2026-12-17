// ==== schweiz-ahv-nummer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly thirteen (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if !s.starts(with: "756".utf8) {
        return .structure
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    let d = digitsOf(s)
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    var sum = 0
    for i in 0..<12 {
        sum += d[i] * (i % 2 == 0 ? 1 : 3)
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - sum % 10) % 10 == d[12] ? nil : .checksum
}
// TESTS
func testChecksCountryPrefixAndEan13() {
    expect("756.9217.0706.00", nil)
    expect("755.9217.0769.85", .structure)
    expect("756.9217.0769.84", .checksum)
}
