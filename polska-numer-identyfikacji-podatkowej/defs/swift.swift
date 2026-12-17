// ==== polska-numer-identyfikacji-podatkowej
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly ten (else Length).
    if let e = checkDigits(s, 10) {
        return e
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    let d = digitsOf(s)
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    let remainder = weightedSum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return remainder != 10 && remainder == d[9] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("0234563218", .checksum)
}
