// ==== malta-passport-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: seven digits. No check digit is applied because none is published.
    checkDigits(s, 7)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456", .length)
}
