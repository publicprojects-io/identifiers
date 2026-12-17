// ==== united-states-social-security-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An SSN is nine digits.
    if let e = checkDigits(s, 9) {
        return e
    }
    // Digits 1-3 are the area number.
    let area = field(s[0..<3])
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if area == 0 || area == 666 || area >= 900 || s[3..<5].elementsEqual("00".utf8) || s[5...].elementsEqual("0000".utf8) {
        return .structure
    }
    return nil
}
// TESTS
func testChecksExcludedAreaGroupAndSerial() {
    expect("123-45-6789", nil)
    expect("000-45-6789", .structure)
    expect("666-45-6789", .structure)
    expect("900-45-6789", .structure)
    expect("123-00-6789", .structure)
    expect("123-45-0000", .structure)
}
