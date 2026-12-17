// ==== yisrael-teudat-zehut
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The full nine-digit form, including leading zeros, is required.
    if let e = checkDigits(s, 9) {
        return e
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    var total = 0
    for (i, n) in digitsOf(s).enumerated() {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        let product = n * (i % 2 == 0 ? 1 : 2)
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? nil : .checksum
}
// TESTS
func testChecksNineDigitsAndLuhn() {
    expect("000000018", nil)
    expect("18", .length)
    expect("000000019", .checksum)
}
