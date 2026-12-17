// ==== libya-al-raqm-al-watani
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A national number is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !(s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2")) {
        return .structure
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    if (1900...2099).contains(field(s[1..<5])) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("11980001234", .length)
    expect("319800012345", .structure)
    expect("118800012345", .structure)
    expect("220050012345", nil)
}
