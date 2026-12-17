// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A VOEN is ten digits.
    if let e = checkDigits(s, 10) {
        return e
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if s[9] == UInt8(ascii: "1") || s[9] == UInt8(ascii: "2") {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("140005742", .length)
    expect("1400057423", .structure)
    expect("1525855852", nil)
}
