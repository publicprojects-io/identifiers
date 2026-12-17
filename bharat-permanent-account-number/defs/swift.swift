// ==== bharat-permanent-account-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // A PAN is exactly ten characters.
    if s.count != 10 {
        return .length
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if !(isUpper(s[..<5]) && isDigits(s[5..<9]) && isUpper(s[9...])) {
        return .structure
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if Array("ABCFGHJLPT".utf8).contains(s[3]) && field(s[5..<9]) != 0 {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("ABCPE1234", .length)
    expect("ABCPE12345", .structure)
    expect("ABCXE1234F", .structure)
    expect("ABCPE0000F", .structure)
    expect("ABCCE1234F", nil)
}
