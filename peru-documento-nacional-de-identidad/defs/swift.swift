// ==== peru-documento-nacional-de-identidad
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if !isUpperAlnum(s) {
        return .characters
    }
    // Eight digits alone, or eight digits plus the check character.
    if s.count != 8 && s.count != 9 {
        return .length
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if !isDigits(s[0..<8]) {
        return .characters
    }
    // Without the optional check character there is nothing more to verify.
    if s.count == 8 {
        return nil
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    let r = weightedSum(digitsOf(s[0..<8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11
    let check = s[8]
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if Array("65432110987".utf8)[r] == check || Array("KJIHGFEDCBA".utf8)[r] == check {
        return nil
    }
    return .checksum
}
// TESTS
func testAcceptsWithOrWithoutTheCheckCharacter() {
    // The bare eight-digit number has no check to fail.
    expect("10117410", nil)
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", nil)
    // A wrong check digit is rejected.
    expect("10117410-3", .checksum)
}

func testCoversWorkedCases() {
    expect("1011741020", .length)
}
