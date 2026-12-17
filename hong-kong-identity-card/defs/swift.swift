// ==== hong-kong-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The number of leading letters: one for most cards, two for some later series.
    var letters = 0
    while letters < s.count && s[letters] >= UInt8(ascii: "A") && s[letters] <= UInt8(ascii: "Z") {
        letters += 1
    }
    let b = s
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    let shape = (1...2).contains(letters)
        && b.count == letters + 7
        && isDigits(s[letters..<(letters + 6)])
        && ((b[b.count - 1] >= UInt8(ascii: "0") && b[b.count - 1] <= UInt8(ascii: "9"))
            || b[b.count - 1] == UInt8(ascii: "A"))
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if !shape {
        return (8...9).contains(b.count) ? .structure : .length
    }
    // Letter values: A is 10 through Z at 35.
    func letter(_ c: UInt8) -> Int {
        Int(c) - 65 + 10
    }
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. b[letters - 1] is the last
    // letter.
    var values = [letters == 1 ? 36 : letter(b[0]), letter(b[letters - 1])]
    // Then the six digits, giving eight values in all.
    values.append(contentsOf: digitsOf(s[letters..<(letters + 6)]))
    // The eight values are weighted 9 down to 2 from the left.
    let sum = weightedSum(values, [9, 8, 7, 6, 5, 4, 3, 2])
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    let expected: UInt8
    switch 11 - sum % 11 {
    case 11:
        expected = UInt8(ascii: "0")
    case 10:
        expected = UInt8(ascii: "A")
    case let n:
        expected = UInt8(ascii: "0") + UInt8(n)
    }
    // The computed character must equal the last character, else Checksum.
    return expected == b[b.count - 1] ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    stripSeparators(value).filter { $0 != UInt8(ascii: "(") && $0 != UInt8(ascii: ")") }
}
// TESTS
func testChecksOneAndTwoLetterPrefixes() {
    expect("A123456(3)", nil)
    expect("AB123402(A)", nil)
    expect("A123404(0)", nil)
    expect("ABC12345(6)", .structure)
    expect("A123456(B)", .structure)
    expect("A123456(4)", .checksum)
}
