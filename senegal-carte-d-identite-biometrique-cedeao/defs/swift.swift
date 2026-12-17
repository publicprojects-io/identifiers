// ==== senegal-carte-d-identite-biometrique-cedeao
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A card number is seventeen digits.
    if let e = checkDigits(s, 17) {
        return e
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !(s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2")) {
        return .structure
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if isCalendarDate(field(s[3..<7]), field(s[7..<9]), field(s[9..<11])) {
        return nil
    }
    return .date
}
// TESTS
func testCoversWorkedCases() {
    expect("1011980011512345", .length)
    expect("30119800115123456", .structure)
    expect("10119800230123456", .date)
    expect("21420000229000011", nil)
}
