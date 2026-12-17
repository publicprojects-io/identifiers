// ==== mongol-registriin-dugaar
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    let letters = Array("АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ".unicodeScalars)
    let letter = { (c: Unicode.Scalar) -> Bool in letters.contains(c) }
    let isDigit = { (c: Unicode.Scalar) -> Bool in c.value >= 0x30 && c.value <= 0x39 }
    // The input bytes come from a Swift String, so they are valid UTF-8; decoding them gives
    // the same Unicode scalars (Rust chars), with no normalization.
    let chars = Array(String(decoding: s, as: UTF8.self).unicodeScalars)
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if chars.isEmpty || !chars.allSatisfy({ isDigit($0) || letter($0) }) {
        return .characters
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if chars.count != 10 {
        return .length
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if !(letter(chars[0]) && letter(chars[1]) && chars[2...].allSatisfy(isDigit)) {
        return .structure
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    let d = chars[2...].map { UInt8($0.value) }
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    let rawMonth = field(d[2..<4])
    let year = rawMonth > 20 ? 2000 + field(d[0..<2]) : 1900 + field(d[0..<2])
    let month = rawMonth > 20 ? rawMonth - 20 : rawMonth
    // The birth date must be a real day, else Date. The control digit is not checked.
    if isCalendarDate(year, month, field(d[4..<6])) {
        return nil
    }
    return .date
}
// TESTS
func testCoversWorkedCases() {
    expect("УБ9001011", .length)
    expect("У190010112", .structure)
    expect("УБ90130112", .date)
    expect("ӨҮ02270934", nil)
    expect("уб90010112", .characters)
    expect("UB90010112", .characters)
}
