// ==== lietuva-pasas
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eight digits. No check digit is applied because none is published.
    checkDigits(s, 8)
}
// TESTS
func testCoversWorkedCases() {
    expect("1234567", .length)
}
