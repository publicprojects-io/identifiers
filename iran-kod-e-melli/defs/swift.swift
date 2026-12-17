// ==== iran-kod-e-melli
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A national code is ten digits (the first three identify the issuing office).
    if let e = checkDigits(s, 10) {
        return e
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if s.allSatisfy({ $0 == s[0] }) {
        return .structure
    }
    let d = digitsOf(s)
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    let remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    let check = remainder < 2 ? remainder : 11 - remainder
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? nil : .checksum
}
// TESTS
func testChecksRepeatedDigitsAndLowRemainders() {
    expect("0499370899", nil)
    expect("0499370090", nil)
    expect("0499370041", nil)
    expect("1111111111", .structure)
    expect("0499370890", .checksum)
}
