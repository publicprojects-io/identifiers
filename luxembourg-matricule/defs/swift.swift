// ==== luxembourg-matricule
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly thirteen (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if !isCalendarDate(field(s[0..<4]), field(s[4..<6]), field(s[6..<8])) {
        return .date
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    let luhn = luhnValid(s[..<12])
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    let verhoeff = verhoeffValid(Array(s[..<11]) + Array(s[12...]))
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? nil : .checksum
}
// TESTS
func testRejectsEachCheckDigit() {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", .checksum)
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", .checksum)
    // Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", .date)
}

func testCoversWorkedCases() {
    expect("189312010573", .length)
}
