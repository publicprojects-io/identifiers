// ==== bharat-aadhaar
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An Aadhaar number is always twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if s[0] == UInt8(ascii: "0") || s[0] == UInt8(ascii: "1") {
        return .structure
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeffValid(s) ? nil : .checksum
}
// TESTS
func testRejectsALeadingOneAndAWrongCheck() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", .structure)
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", .checksum)
}
