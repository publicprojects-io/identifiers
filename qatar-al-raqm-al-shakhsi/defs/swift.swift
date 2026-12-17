// ==== qatar-al-raqm-al-shakhsi
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A QID is eleven digits.
    if let e = checkDigits(s, 11) {
        return e
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if s[0] == UInt8(ascii: "2") || s[0] == UInt8(ascii: "3") {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("2856341234", .length)
    expect("18563412345", .structure)
}
