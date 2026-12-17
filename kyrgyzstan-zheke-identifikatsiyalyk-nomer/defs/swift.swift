// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A personal identification number (PIN) is fourteen digits.
    if let e = checkDigits(s, 14) {
        return e
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if !(s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2")) {
        return .structure
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if isCalendarDate(field(s[5..<9]), field(s[3..<5]), field(s[1..<3])) {
        return nil
    }
    return .date
}
// TESTS
func testCoversWorkedCases() {
    expect("2150119901001", .length)
    expect("01501199010012", .structure)
    expect("23002199010012", .date)
    expect("12902200050011", nil)
}
