// ==== indonesia-nomor-induk-kependudukan
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A NIK is sixteen digits.
    if let e = checkDigits(s, 16) {
        return e
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if s[0..<2].elementsEqual("00".utf8) {
        return .structure
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    var day = field(s[6..<8])
    if day > 40 {
        day -= 40
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return isMonthDay(field(s[8..<10]), day) ? nil : .date
}
// TESTS
func testCoversWorkedCases() {
    expect("0071014501800001", .structure)
}
