// ==== al-kuwayt-al-raqm-al-madani
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A Civil ID number is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    let d = digitsOf(s)
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if !(2...3).contains(d[0]) {
        return .structure
    }
    // Map 2 to 1900 and 3 to 2000.
    let century = 1700 + d[0] * 100
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if !isCalendarDate(century + field(s[1..<3]), field(s[3..<5]), field(s[5..<7])) {
        return .date
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    let check = 11 - weightedSum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if check < 10 && check == d[11] {
        return nil
    }
    return .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("29001150123", .length)
    expect("190011501239", .structure)
    expect("290013501239", .date)
    expect("290011501238", .checksum)
    expect("290011501247", nil)
    expect("000000000027", .structure)
}
