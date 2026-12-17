// ==== viet-nam-can-cuoc-cong-dan
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: twelve digits. No check digit is applied because none is published.
    checkDigits(s, 12)
}
// TESTS
func testCoversWorkedCases() {
    expect("00108012345", .length)
}
