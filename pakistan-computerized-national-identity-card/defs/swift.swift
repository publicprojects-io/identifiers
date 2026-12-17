// ==== pakistan-computerized-national-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters), thirteen of them (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (UInt8(ascii: "1")...UInt8(ascii: "7")).contains(s[0]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("352021234567", .length)
    expect("0520212345671", .structure)
}
