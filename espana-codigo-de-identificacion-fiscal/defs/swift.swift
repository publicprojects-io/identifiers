// ==== espana-codigo-de-identificacion-fiscal
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear (else Characters).
    if !isUpperAlnum(s) {
        return .characters
    }
    // Eight digits plus one letter: nine characters (else Length).
    if s.count != 9 {
        return .length
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if !isDigits(s[..<8]) || !(s[8] >= UInt8(ascii: "A") && s[8] <= UInt8(ascii: "Z")) {
        return .structure
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    let table = Array("TRWAGMYFPDXBNJZSQVHLCKE".utf8)
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    let index = Int(number(s[..<8]) % 23)
    // Position 9 must be that letter; otherwise Checksum.
    return table[index] == s[8] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("99111222J", nil)
    expect("99111222M", .checksum)
}
