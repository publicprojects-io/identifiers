// ==== mexico-clave-unica-de-registro-de-poblacion
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if s.isEmpty {
        return .characters
    }
    var i = 0
    while i < s.count {
        let c = s[i]
        if (c >= UInt8(ascii: "0") && c <= UInt8(ascii: "9")) || (c >= UInt8(ascii: "A") && c <= UInt8(ascii: "Z")) {
            i += 1
        } else if c == 0xC3 && i + 1 < s.count && s[i + 1] == 0x91 {
            // Ñ is the two UTF-8 bytes C3 91.
            i += 2
        } else {
            return .characters
        }
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if scalarCount(s) != 18 {
        return .length
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if s.count != 18 {
        return .structure
    }
    let b = s
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    let shape = isUpper(s[0..<4])
        && isDigits(s[4..<10])
        && (b[10] == UInt8(ascii: "H") || b[10] == UInt8(ascii: "M") || b[10] == UInt8(ascii: "X"))
        && isUpper(s[11..<16])
        && isUpperAlnum(s[16..<17])
        && b[17] >= UInt8(ascii: "0") && b[17] <= UInt8(ascii: "9")
    // A character of the right kind in the wrong place is Structure.
    if !shape {
        return .structure
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if !isMonthDay(field(s[6..<8]), field(s[8..<10])) {
        return .date
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    func value(_ c: UInt8) -> Int {
        if c >= UInt8(ascii: "0") && c <= UInt8(ascii: "9") {
            return Int(c) - 48
        }
        if c >= UInt8(ascii: "A") && c <= UInt8(ascii: "N") {
            return Int(c) - 65 + 10
        }
        return Int(c) - 65 + 11
    }
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    var sum = 0
    for i in 0..<17 {
        sum += value(b[i]) * (18 - i)
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - sum % 10) % 10 == Int(b[17]) - 48 ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // A CURP has no separators to strip, so the value is used exactly as given.
    value
}
// TESTS
func testCoversWorkedCases() {
    expect("GODE561231HDFRRN0", .length)
    expect("0ODE561231HDFRRN00", .structure)
    expect("GODE560231HDFRRN00", .date)
    expect("AODE561231HDFRRN00", .checksum)
}

func testChecksSexLetterAndEnye() {
    expect("GODE560229XDFRRN04", nil)
    expect("GODE561231\u{00d1}DFRRN00", .structure)
    expect("GODE561231ZDFRRN00", .structure)
}
