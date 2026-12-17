// ==== sverige-personnummer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), ten or twelve of them (else Length).
    if let e = checkDigits(s, 10, 12) {
        return e
    }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    let ten = s.count == 12 ? Array(s[2...]) : s
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    let mm = field(ten[2..<4])
    var dd = field(ten[4..<6])
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if dd > 60 {
        dd -= 60
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    let dateOK: Bool
    if s.count == 12 {
        dateOK = isCalendarDate(field(s[0..<4]), mm, dd)
    } else {
        dateOK = (1...12).contains(mm) && (1...31).contains(dd)
    }
    // An impossible date is reported as Date.
    if !dateOK {
        return .date
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return luhnValid(ten) ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    stripSeparators(value).filter { $0 != UInt8(ascii: "+") }
}
// TESTS
func testChecksPlusCoordinationAndLeapYears() {
    expect("811218+9876", nil)
    expect("811278-9873", nil)
    expect("20000229-2399", nil)
    expect("19000229-2399", .date)
    expect("19811218-9877", .checksum)
}
