// ==== magyarorszag-taj-szam
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly nine (else Length).
    if let e = checkDigits(s, 9) {
        return e
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    let d = digitsOf(s)
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    return weightedSum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8] ? nil : .checksum
}
// TESTS
func testChecksAlternatingThreeSevenWeights() {
    expect("111 111 110", nil)
    expect("123 456 788", nil)
    expect("111 111 111", .checksum)
}
