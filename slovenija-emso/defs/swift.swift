// ==== slovenija-emso
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly thirteen (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    let d = digitsOf(s)
    // Positions 5-7 are the last three digits of the year of birth.
    let yyy = field(s[4..<7])
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    let year = yyy < 100 ? 2000 + yyy : 1000 + yyy
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if !isCalendarDate(year, field(s[2..<4]), field(s[0..<2])) {
        return .date
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    let n = 11 - weightedSum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11
    let check = n == 11 ? 0 : n
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return check != 10 && check == d[12] ? nil : .checksum
}
// TESTS
func testChecksMillenniumYearAndUnissuedTen() {
    expect("2902000500004", nil)
    expect("0101006500030", nil)
    expect("0101006500090", .checksum)
    expect("2902900500004", .date)
}
