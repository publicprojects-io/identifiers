// ==== turkiye-tc-kimlik-numarasi
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly eleven (else Length).
    if let e = checkDigits(s, 11) {
        return e
    }
    // Numbers are never issued with a leading zero (Structure).
    if s[0] == UInt8(ascii: "0") {
        return .structure
    }
    // Signed digit values, because the first check subtracts and can go negative.
    let d = digitsOf(s)
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    let odd = d[0] + d[2] + d[4] + d[6] + d[8]
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    let even = d[1] + d[3] + d[5] + d[7]
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if ((odd * 7 - even) % 10 + 10) % 10 != d[9] {
        return .checksum
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    return d[..<10].reduce(0, +) % 10 == d[10] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("00000000146", .structure)
    expect("20000000146", .checksum)
}
