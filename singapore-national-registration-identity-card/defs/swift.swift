// ==== singapore-national-registration-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if s.count != 9 {
        return .length
    }
    let b = s
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if !Array("STFG".utf8).contains(b[0]) || !isDigits(s[1..<8]) || !(b[8] >= UInt8(ascii: "A") && b[8] <= UInt8(ascii: "Z")) {
        return .structure
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    let offset = b[0] == UInt8(ascii: "T") || b[0] == UInt8(ascii: "G") ? 4 : 0
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    let sum = weightedSum(digitsOf(s[1..<8]), [2, 7, 6, 5, 4, 3, 2]) + offset
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    let table = Array((b[0] == UInt8(ascii: "S") || b[0] == UInt8(ascii: "T") ? "JZIHGFEDCBA" : "XWUTRQPNMLK").utf8)
    // The looked-up letter must equal the ninth character, else Checksum.
    return table[sum % 11] == b[8] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("S1234567", .length)
    expect("01234567D", .structure)
    expect("F1234567D", .checksum)
}
