// ==== bharat-ayushman-bharat-health-account-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: fourteen digits. No check digit is applied because none is published.
    checkDigits(s, 14)
}
// TESTS
func testCoversWorkedCases() {
    expect("1234567890123", .length)
}
