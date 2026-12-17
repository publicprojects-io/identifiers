// ==== pilipinas-philhealth-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    checkDigits(s, 12)
}
// TESTS
func testCoversWorkedCases() {
    expect("12345678901", .length)
}
