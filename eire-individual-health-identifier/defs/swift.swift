// ==== eire-individual-health-identifier
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    checkDigits(s, 10)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456789", .length)
}
