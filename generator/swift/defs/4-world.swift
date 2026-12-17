// ==== al-jazair-al-raqm-al-tarifi-al-watani
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    checkDigits(s, 18)
}
// TESTS
func testCoversWorkedCases() {
    expect("10900160123456001", .length)
}

// ==== al-kuwayt-al-raqm-al-madani
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A Civil ID number is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    let d = digitsOf(s)
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if !(2...3).contains(d[0]) {
        return .structure
    }
    // Map 2 to 1900 and 3 to 2000.
    let century = 1700 + d[0] * 100
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if !isCalendarDate(century + field(s[1..<3]), field(s[3..<5]), field(s[5..<7])) {
        return .date
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    let check = 11 - weightedSum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if check < 10 && check == d[11] {
        return nil
    }
    return .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("29001150123", .length)
    expect("190011501239", .structure)
    expect("290013501239", .date)
    expect("290011501238", .checksum)
    expect("290011501247", nil)
    expect("000000000027", .structure)
}

// ==== al-urdun-al-raqm-al-watani
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: ten digits. No check digit is applied because none is published.
    checkDigits(s, 10)
}
// TESTS
func testCoversWorkedCases() {
    expect("957101234", .length)
}

// ==== angola-bilhete-de-identidade
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear once separators are removed.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Nine digits, two characters and three digits make fourteen.
    if s.count != 14 {
        return .length
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    if isDigits(s[..<9]) && isDigits(s[11...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("000000000LA00", .length)
    expect("00000000ALA000", .structure)
    expect("000000000LA00A", .structure)
    expect("12345678901000", nil)
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // A FIN is exactly seven characters.
    if s.count != 7 {
        return .length
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    if s.contains(UInt8(ascii: "O")) {
        return .structure
    }
    return nil
}
// TESTS
func testCoversWorkedCases() {
    expect("5VBK5V", .length)
    expect("5VBK5VO", .structure)
    expect("5VBK5V0", nil)
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A VOEN is ten digits.
    if let e = checkDigits(s, 10) {
        return e
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if s[9] == UInt8(ascii: "1") || s[9] == UInt8(ascii: "2") {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("140005742", .length)
    expect("1400057423", .structure)
    expect("1525855852", nil)
}

// ==== bharat-ayushman-bharat-health-account-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: fourteen digits. No check digit is applied because none is published.
    checkDigits(s, 14)
}
// TESTS
func testCoversWorkedCases() {
    expect("1234567890123", .length)
}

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

// ==== kenya-kra-personal-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // A KRA PIN is exactly eleven characters.
    if s.count != 11 {
        return .length
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    if (s[0] == UInt8(ascii: "A") || s[0] == UInt8(ascii: "P")) && isDigits(s[1..<10]) && isUpper(s[10...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("A12345678Z", .length)
    expect("B123456789Z", .structure)
    expect("A1234567890", .structure)
    expect("P051234567Q", nil)
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A personal identification number (PIN) is fourteen digits.
    if let e = checkDigits(s, 14) {
        return e
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if !(s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2")) {
        return .structure
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if isCalendarDate(field(s[5..<9]), field(s[3..<5]), field(s[1..<3])) {
        return nil
    }
    return .date
}
// TESTS
func testCoversWorkedCases() {
    expect("2150119901001", .length)
    expect("01501199010012", .structure)
    expect("23002199010012", .date)
    expect("12902200050011", nil)
}

// ==== libya-al-raqm-al-watani
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A national number is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !(s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2")) {
        return .structure
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    if (1900...2099).contains(field(s[1..<5])) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("11980001234", .length)
    expect("319800012345", .structure)
    expect("118800012345", .structure)
    expect("220050012345", nil)
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A NUIT is nine digits.
    if let e = checkDigits(s, 9) {
        return e
    }
    let d = digitsOf(s)
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    let remainder = weightedSum(d, [8, 9, 4, 5, 6, 7, 8, 9]) % 11
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    let check = remainder == 10 ? 1 : remainder
    if check == d[8] {
        return nil
    }
    return .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("12345678", .length)
    expect("123456784", .checksum)
    expect("401626638", nil)
    expect("100000131", nil)
    expect("100000130", .checksum)
}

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

// ==== pilipinas-philsys-card-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: sixteen digits. No check digit is applied because none is published.
    checkDigits(s, 16)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456789012", .length)
}

// ==== qatar-al-raqm-al-shakhsi
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A QID is eleven digits.
    if let e = checkDigits(s, 11) {
        return e
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if s[0] == UInt8(ascii: "2") || s[0] == UInt8(ascii: "3") {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("2856341234", .length)
    expect("18563412345", .structure)
}

// ==== sakartvelo-piradi-nomeri
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    checkDigits(s, 11)
}
// TESTS
func testCoversWorkedCases() {
    expect("0100101234", .length)
}

// ==== senegal-carte-d-identite-biometrique-cedeao
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A card number is seventeen digits.
    if let e = checkDigits(s, 17) {
        return e
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !(s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2")) {
        return .structure
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if isCalendarDate(field(s[3..<7]), field(s[7..<9]), field(s[9..<11])) {
        return nil
    }
    return .date
}
// TESTS
func testCoversWorkedCases() {
    expect("1011980011512345", .length)
    expect("30119800115123456", .structure)
    expect("10119800230123456", .date)
    expect("21420000229000011", nil)
}

// ==== senegal-numero-d-identification-national
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Thirteen digits, or fourteen with the differentiation index.
    if let e = checkDigits(s, 13, 14) {
        return e
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if s[0] == UInt8(ascii: "1") || s[0] == UInt8(ascii: "2") {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("123419850123", .length)
    expect("3234198501234", .structure)
    expect("22341985012341", nil)
}

// ==== uganda-national-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // A NIN is exactly fourteen characters.
    if s.count != 14 {
        return .length
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if isUpper(s[..<2]) && isDigits(s[2..<10]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("CM90123456ABC", .length)
    expect("C190123456ABCD", .structure)
    expect("CM9012345AABCD", .structure)
    expect("CF85012345678X", nil)
}

// ==== zambia-national-registration-card-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A National Registration Card number is nine digits once the slashes are removed.
    if let e = checkDigits(s, 9) {
        return e
    }
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    if s[8] >= UInt8(ascii: "1") && s[8] <= UInt8(ascii: "3") {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("12345678", .length)
    expect("123456/78/4", .structure)
    expect("479974/11/3", nil)
}

// ==== zimbabwe-national-registration-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The check letters in order of remainder, 0 to 22.
    let letters = Array("ZABCDEFGHJKLMNPQRSTVWXY".utf8)
    // Only digits and upper-case letters may appear once separators are removed.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if !(11...12).contains(s.count) {
        return .length
    }
    let n = s.count
    let letter = s[n - 3]
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if !(isDigits(s[..<(n - 3)]) && isUpper(s[(n - 3)..<(n - 2)]) && isDigits(s[(n - 2)...])) {
        return .structure
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    if letters[modulo(s[..<(n - 3)], 23)] == letter {
        return nil
    }
    return .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("63123456B7", .length)
    expect("63123456778", .structure)
    expect("63-123456C78", .checksum)
    expect("70-128273H70", nil)
    expect("70-1282730L70", nil)
    expect("08-123456S08", nil)
}
