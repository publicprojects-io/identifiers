// ==== pilipinas-philsys-card-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: sixteen digits. No check digit is applied because none is published.
    checkDigits(s, 16)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456789012", .length)
}
