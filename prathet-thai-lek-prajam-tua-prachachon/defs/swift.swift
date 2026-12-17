// ==== prathet-thai-lek-prajam-tua-prachachon
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    if let e = checkDigits(s, 13) {
        return e
    }
    let d = digitsOf(s)
    // The first twelve digits are weighted 13 down to 2 from the left.
    let sum = weightedSum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - sum % 11) % 10 == d[12] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("0101700203514", .checksum)
}
