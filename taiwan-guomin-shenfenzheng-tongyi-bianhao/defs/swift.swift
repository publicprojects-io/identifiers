// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only upper-case letters and digits occur; anything else is Characters.
    if !isUpperAlnum(s) {
        return .characters
    }
    // One letter and nine digits: ten characters.
    if s.count != 10 {
        return .length
    }
    let b = s
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if !(b[0] >= UInt8(ascii: "A") && b[0] <= UInt8(ascii: "Z")) || !Array("1289".utf8).contains(b[1]) || !isDigits(s[1...]) {
        return .structure
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    let letters = Array("ABCDEFGHJKLMNPQRSTUVXYWZIO".utf8)
    // The two-digit code for the first letter (its index in that order plus 10).
    let code = (letters.firstIndex(of: b[0]) ?? 0) + 10
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    let d = digitsOf(s[1...])
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    let sum = code / 10 + code % 10 * 9 + weightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 == 0 ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("0123456789", .structure)
    expect("B123456789", .checksum)
}
