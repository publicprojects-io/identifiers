// ==== hanguk-jumin-deungnok-beonho
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters), thirteen of them (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century: Int
    switch s[6] {
    case UInt8(ascii: "9"), UInt8(ascii: "0"):
        century = 1800
    case UInt8(ascii: "1"), UInt8(ascii: "2"), UInt8(ascii: "5"), UInt8(ascii: "6"):
        century = 1900
    default:
        century = 2000
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if isCalendarDate(century + field(s[0..<2]), field(s[2..<4]), field(s[4..<6])) {
        return nil
    }
    return .date
}
// TESTS
func testUsesTheCenturyDigit() {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", nil)
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", .date)
}

func testCoversWorkedCases() {
    expect("800101123456", .length)
}
