// ==== liechtenstein-national-identity-card-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if lettersThenDigits(s, 2, 8) == nil {
        return nil
    }
    return lettersThenDigits(s, 2, 9)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
private func lettersThenDigits(_ s: [UInt8], _ letters: Int, _ digits: Int) -> ErrorKind? {
    // Reject anything outside digits and upper-case letters first.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The total length is fixed by the layout.
    if s.count != letters + digits {
        return .length
    }
    // The prefix must be all letters and the rest all digits.
    if isUpper(s[..<letters]) && isDigits(s[letters...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("ID0221435860", .length)
    expect("0D022143586", .structure)
}
