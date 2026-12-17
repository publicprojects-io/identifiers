// ==== australia-individual-healthcare-identifier
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An IHI is sixteen digits, in the same format as a card number.
    if let e = checkDigits(s, 16) {
        return e
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if !s[0..<6].elementsEqual("800360".utf8) {
        return .structure
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("800360876543210", .length)
    expect("0003608765432109", .structure)
    expect("8003600765432109", .checksum)
}
