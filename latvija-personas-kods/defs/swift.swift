// ==== latvija-personas-kods
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly eleven (else Length).
    if let e = checkDigits(s, 11) {
        return e
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if s.starts(with: "32".utf8) {
        return nil
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    let d = digitsOf(s)
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if d[6] > 2 {
        return .structure
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    let century = 1800 + d[6] * 100
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if !isCalendarDate(century + field(s[4..<6]), field(s[2..<4]), field(s[0..<2])) {
        return .date
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    let sum = weightedSum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    let check = (((1101 - sum) % 11) + 11) % 11 % 10
    // The eleventh digit must match; otherwise Checksum.
    return check == d[10] ? nil : .checksum
}
// TESTS
func testChecksModernPrefixAndLegacyCentury() {
    expect("32009999999", nil)
    expect("290200-20017", nil)
    expect("290200-00017", .date)
    expect("161175-39997", .structure)
    expect("161175-19998", .checksum)
}
