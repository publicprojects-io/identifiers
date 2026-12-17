// ==== malaysia-kad-pengenalan
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A MyKad number is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return isMonthDay(field(s[2..<4]), field(s[4..<6])) ? nil : .date
}
// TESTS
func testChecksMonthDayAndLeapDay() {
    expect("800101-14-5678", nil)
    expect("990229-14-5678", nil)
    expect("800230-14-5678", .date)
}
