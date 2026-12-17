// ==== united-kingdom-national-health-service-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if let e = checkDigits(s, 10) {
        return e
    }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    let d = digitsOf(s)
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    let remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    let check = remainder == 0 ? 0 : 11 - remainder
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if check == 10 || check != d[9] {
        return .checksum
    }
    // All rules passed.
    return nil
}
// TESTS
func testChecksModulus11AndUnissuedTen() {
    expect("9434765080", nil)
    expect("9434765030", .checksum)
    expect("9434765918", .checksum)
}
