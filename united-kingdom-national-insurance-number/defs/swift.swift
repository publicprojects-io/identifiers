// ==== united-kingdom-national-insurance-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear (else Characters).
    if !isUpperAlnum(s) {
        return .characters
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if s.count != 9 {
        return .length
    }
    let b = s
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    let firstOK = { (c: UInt8) -> Bool in
        c >= UInt8(ascii: "A") && c <= UInt8(ascii: "Z") && !"DFIQUV".utf8.contains(c)
    }
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    let shape = firstOK(b[0])
        && firstOK(b[1])
        && b[1] != UInt8(ascii: "O")
        && isDigits(s[2..<8])
        && b[8] >= UInt8(ascii: "A") && b[8] <= UInt8(ascii: "D")
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if !shape || ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"].contains(where: { s[..<2].elementsEqual($0.utf8) }) {
        return .structure
    }
    // There is no check digit, so the shape is all that can be verified.
    return nil
}
// TESTS
func testCoversProseExample() {
    expect("AB123456A", nil)
}
