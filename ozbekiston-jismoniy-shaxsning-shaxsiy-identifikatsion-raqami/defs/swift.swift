// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters), fourteen of them (else Length).
    if let e = checkDigits(s, 14) {
        return e
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (UInt8(ascii: "1")...UInt8(ascii: "6")).contains(s[0]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("3123456789012", .length)
    expect("01234567890123", .structure)
}
