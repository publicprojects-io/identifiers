// ==== portugal-numero-de-identificacao-fiscal
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly nine (else Length).
    if let e = checkDigits(s, 9) {
        return e
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    let d = digitsOf(s)
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    let check = 11 - weightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) == d[8] ? nil : .checksum
}
// TESTS
func testChecksTenAndElevenMapToZero() {
    expect("123456789", nil)
    expect("200000080", nil)
    expect("200000020", nil)
    expect("123456780", .checksum)
}
