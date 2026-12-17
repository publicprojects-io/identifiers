// ==== slovensko-pas
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    lettersThenDigits(s, 2, 7)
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
    expect("AB123456", .length)
    expect("0B1234567", .structure)
}
