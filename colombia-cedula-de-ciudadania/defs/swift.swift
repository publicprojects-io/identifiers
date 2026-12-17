// ==== colombia-cedula-de-ciudadania
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    checkDigits(s, 6, 7, 8, 9, 10)
}
// TESTS
func testCoversWorkedCases() {
    expect("10203040500", .length)
}
