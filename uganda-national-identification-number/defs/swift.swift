// ==== uganda-national-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // A NIN is exactly fourteen characters.
    if s.count != 14 {
        return .length
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if isUpper(s[..<2]) && isDigits(s[2..<10]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("CM90123456ABC", .length)
    expect("C190123456ABCD", .structure)
    expect("CM9012345AABCD", .structure)
    expect("CF85012345678X", nil)
}
