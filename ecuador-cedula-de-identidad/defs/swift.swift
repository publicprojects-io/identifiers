// ==== ecuador-cedula-de-identidad
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A cédula is exactly ten digits.
    if let e = checkDigits(s, 10) {
        return e
    }
    let d = digitsOf(s)
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    let province = field(s[0..<2])
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if !((1...24).contains(province) || province == 30) || d[2] > 5 {
        return .structure
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    var sum = 0
    for i in 0..<9 {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        let product = d[i] * (i % 2 == 0 ? 2 : 1)
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - sum % 10) % 10 == d[9] ? nil : .checksum
}
// TESTS
func testChecksProvinceAbroadAndPersonDigit() {
    expect("1710034065", nil)
    expect("3010034068", nil)
    expect("2510034065", .structure)
    expect("1760034065", .structure)
    expect("1710034066", .checksum)
}
