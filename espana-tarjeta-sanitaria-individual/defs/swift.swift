// ==== espana-tarjeta-sanitaria-individual
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (8...16).contains(s.count) {
        return nil
    }
    return .length
}
// TESTS
func testCoversWorkedCases() {
    expect("00000000000000000000", .length)
}
