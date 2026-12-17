// ==== sakartvelo-piradi-nomeri
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    checkDigits(s, 11)
}
// TESTS
func testCoversWorkedCases() {
    expect("0100101234", .length)
}
