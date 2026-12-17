// ==== romania-cod-numeric-personal
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly thirteen (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    let d = digitsOf(s)
    // The first digit is 1-9; 0 is never used (Structure).
    if d[0] == 0 {
        return .structure
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    let county = field(s[7..<9])
    if !((1...46).contains(county) || county == 51 || county == 52) {
        return .structure
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    let month = field(s[3..<5])
    let day = field(s[5..<7])
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    let century: Int?
    switch d[0] {
    case 1, 2:
        century = 1900
    case 3, 4:
        century = 1800
    case 5, 6:
        century = 2000
    default:
        century = nil
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    let dateOK: Bool
    if let c = century {
        dateOK = isCalendarDate(c + field(s[1..<3]), month, day)
    } else {
        dateOK = isMonthDay(month, day)
    }
    // An impossible date is reported as Date.
    if !dateOK {
        return .date
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    let remainder = weightedSum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder == 10 ? 1 : remainder) == d[12] ? nil : .checksum
}
// TESTS
func testChecksCountiesForeignersAndRemainderTen() {
    expect("5000229510010", nil)
    expect("7990229010012", nil)
    expect("1800101010041", nil)
    expect("0800101221144", .structure)
    expect("1800101471144", .structure)
    expect("3000229010010", .date)
    expect("1800101221145", .checksum)
}
