// ==== nederland-burgerservice-nummer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly nine (else Length).
    if let e = checkDigits(s, 9) {
        return e
    }
    // Signed digit values, because the last digit has a negative weight.
    let d = digitsOf(s)
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    let sum = weightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2, -1])
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    return sum % 11 == 0 && sum != 0 ? nil : .checksum
}
// TESTS
func testChecksElfproefAndRejectsAllZeros() {
    expect("111222333", nil)
    expect("000000000", .checksum)
    expect("111222334", .checksum)
}
