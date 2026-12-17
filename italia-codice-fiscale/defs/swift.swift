// ==== italia-codice-fiscale
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    let omocodia = Array("LMNPQRSTUV".utf8)
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    let months = Array("ABCDEHLMPRST".utf8)
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    let odd: [Int] = [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    ]
    // Only digits and upper-case letters may appear (else Characters).
    if !isUpperAlnum(s) {
        return .characters
    }
    // Always sixteen characters (else Length).
    if s.count != 16 {
        return .length
    }
    let b = s
    let upper = { (c: UInt8) -> Bool in c >= UInt8(ascii: "A") && c <= UInt8(ascii: "Z") }
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    let numeric = { (c: UInt8) -> Bool in (c >= UInt8(ascii: "0") && c <= UInt8(ascii: "9")) || omocodia.contains(c) }
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    let shape = b[..<6].allSatisfy(upper)
        && numeric(b[6])
        && numeric(b[7])
        && upper(b[8])
        && numeric(b[9])
        && numeric(b[10])
        && upper(b[11])
        && b[12..<15].allSatisfy(numeric)
        && upper(b[15])
    if !shape {
        return .structure
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement. The
    // position is always below 10, so the fallback to 0 is never used.
    let digit = { (c: UInt8) -> Int in
        if let i = omocodia.firstIndex(of: c) {
            return i
        }
        return Int(c) - 48
    }
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    guard let month = months.firstIndex(of: b[8]) else {
        return .date
    }
    // Positions 10-11 are the day of birth.
    var day = digit(b[9]) * 10 + digit(b[10])
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if day > 40 {
        day -= 40
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if !isMonthDay(month + 1, day) {
        return .date
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    var sum = 0
    for i in 0..<15 {
        let c = b[i]
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        let value = c <= UInt8(ascii: "9") ? Int(c) - 48 : Int(c) - 65
        sum += i % 2 == 0 ? odd[value] : value
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return Int(b[15]) - 65 == sum % 26 ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    value.filter { $0 != UInt8(ascii: " ") }
}
// TESTS
func testCoversWorkedCases() {
    expect("RSSMRA62B25E205I", nil)
    expect("RSSMRA62B25E205Y", .checksum)
}

func testChecksFemaleDayAndOmocodia() {
    expect("RSSMRA85T50A562W", nil)
    expect("RSSMRA85T10A56NH", nil)
    expect("RSSMRA85G10A562S", .date)
    expect("RSSMRA85B70A562S", .date)
    expect("RSSMRA85T101562S", .structure)
}
