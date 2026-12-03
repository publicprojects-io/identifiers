// ==== aotearoa-national-health-index
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
    // A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
    let letters = Array("ABCDEFGHJKLMNPQRSTUVWXYZ".utf8)
    // Anything other than digits and upper-case letters is a Characters error.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Both formats are exactly seven characters long; anything else is a Length error.
    if s.count != 7 {
        return .length
    }
    // True when the byte is one of the 24 NHI letters (so I and O are rejected).
    let letter = { (c: UInt8) -> Bool in letters.contains(c) }
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if !(s[0..<3].allSatisfy(letter) && isDigits(s[3..<5])) {
        return .structure
    }
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if letter(s[5]) && letter(s[6]) {
        return nil
    }
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if !isDigits(s[5..<7]) {
        return .structure
    }
    // Value of one character: a letter is its 1-based position in the alphabet, a digit its
    // face value. Only letters and digits can reach here.
    let value = { (c: UInt8) -> Int in
        if let i = letters.firstIndex(of: c) {
            return i + 1
        }
        return Int(c) - 48
    }
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    let values = s[0..<6].map(value)
    let remainder = weightedSum(values, [7, 6, 5, 4, 3, 2]) % 11
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if remainder == 0 {
        return .checksum
    }
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    if (11 - remainder) % 10 == Int(s[6]) - 48 {
        return nil
    }
    return .checksum
}
// TESTS
func testChecksTheOriginalFormat() {
    // A valid original-format number whose check digit matches.
    expect("ZZZ0024", nil)
    // Another valid number with ordinary letters, from the published test range.
    expect("ABC1235", nil)
    // The same payload as a valid number with a wrong final digit fails the check.
    expect("ZZZ0017", .checksum)
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    expect("ZZI0016", .structure)
    // Lower-case letters are not accepted.
    expect("zzz0016", .characters)
}
func testAcceptsTheNewFormatShape() {
    // AAANNAX: the new format is accepted on shape alone.
    expect("ABC12DV", nil)
    // A letter then a digit at the end fits neither format.
    expect("ABC12D1", .structure)
    // The letter O is excluded from the alphabet in the new format too.
    expect("ABC12OV", .structure)
}

func testCoversWorkedCases() {
    expect("ZZZ001", .length)
}

// ==== brasil-cartao-nacional-de-saude
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    if let e = checkDigits(s, 15) {
        return e
    }
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if !Array("12789".utf8).contains(s[0]) {
        return .structure
    }
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    let weights = Array((1...15).reversed())
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    if weightedSum(digitsOf(s), weights) % 11 == 0 {
        return nil
    }
    return .checksum
}
// TESTS
func testChecksTheWeightedSum() {
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    expect("700000000000006", .checksum)
    // A leading 3 is not a card type that is issued.
    expect("300000000000005", .structure)
}

func testCoversWorkedCases() {
    expect("70000000000000", .length)
}

// ==== cesko-cestovni-pas
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    checkDigits(s, 8, 9)
}
// TESTS
func testCoversWorkedCases() {
    expect("1234567", .length)
}

// ==== kypros-national-passport-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    let ok: Bool
    switch s[0] {
    case UInt8(ascii: "E"):
        ok = s.count == 7
    case UInt8(ascii: "K"):
        ok = s.count == 9
    default:
        return .structure
    }
    // A known series letter with the other series' length (or any other length) is Length.
    if !ok {
        return .length
    }
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    if isDigits(s[1...]) {
        return nil
    }
    return .structure
}
// TESTS
func testAcceptsBothGenerations() {
    // An older E-series passport number of seven characters.
    expect("E123456", nil)
    // An E-series number with the K-series length is rejected on length.
    expect("E12345678", .length)
    // X is not a passport series letter.
    expect("X1234567", .structure)
}

// ==== ellada-dematerialised-securities-system
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: ten digits. No check digit is applied because none is published.
    checkDigits(s, 10)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456789", .length)
}

// ==== espana-tarjeta-sanitaria-individual
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (8...16).contains(s.count) {
        return nil
    }
    return .length
}
// TESTS
func testCoversWorkedCases() {
    expect("00000000000000000000", .length)
}

// ==== eire-individual-health-identifier
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    checkDigits(s, 10)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456789", .length)
}

// ==== liechtenstein-national-identity-card-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if lettersThenDigits(s, 2, 8) == nil {
        return nil
    }
    return lettersThenDigits(s, 2, 9)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
private func lettersThenDigits(_ s: [UInt8], _ letters: Int, _ digits: Int) -> ErrorKind? {
    // Reject anything outside digits and upper-case letters first.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The total length is fixed by the layout.
    if s.count != letters + digits {
        return .length
    }
    // The prefix must be all letters and the rest all digits.
    if isUpper(s[..<letters]) && isDigits(s[letters...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("ID0221435860", .length)
    expect("0D022143586", .structure)
}

// ==== liechtenstein-passport-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    lettersThenDigits(s, 1, 5)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
private func lettersThenDigits(_ s: [UInt8], _ letters: Int, _ digits: Int) -> ErrorKind? {
    // Reject anything outside digits and upper-case letters first.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The total length is fixed by the layout.
    if s.count != letters + digits {
        return .length
    }
    // The prefix must be all letters and the rest all digits.
    if isUpper(s[..<letters]) && isDigits(s[letters...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("R0053", .length)
    expect("000536", .structure)
}

// ==== portugal-passaporte
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    lettersThenDigits(s, 1, 6)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
private func lettersThenDigits(_ s: [UInt8], _ letters: Int, _ digits: Int) -> ErrorKind? {
    // Reject anything outside digits and upper-case letters first.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The total length is fixed by the layout.
    if s.count != letters + digits {
        return .length
    }
    // The prefix must be all letters and the rest all digits.
    if isUpper(s[..<letters]) && isDigits(s[letters...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("C12345", .length)
    expect("0123456", .structure)
}

// ==== romania-pasaport
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    lettersThenDigits(s, 2, 6)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
private func lettersThenDigits(_ s: [UInt8], _ letters: Int, _ digits: Int) -> ErrorKind? {
    // Reject anything outside digits and upper-case letters first.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The total length is fixed by the layout.
    if s.count != letters + digits {
        return .length
    }
    // The prefix must be all letters and the rest all digits.
    if isUpper(s[..<letters]) && isDigits(s[letters...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("AB12345", .length)
    expect("0B123456", .structure)
}

// ==== slovensko-pas
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    lettersThenDigits(s, 2, 7)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
private func lettersThenDigits(_ s: [UInt8], _ letters: Int, _ digits: Int) -> ErrorKind? {
    // Reject anything outside digits and upper-case letters first.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The total length is fixed by the layout.
    if s.count != letters + digits {
        return .length
    }
    // The prefix must be all letters and the rest all digits.
    if isUpper(s[..<letters]) && isDigits(s[letters...]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("AB123456", .length)
    expect("0B1234567", .structure)
}

// ==== lietuva-pasas
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eight digits. No check digit is applied because none is published.
    checkDigits(s, 8)
}
// TESTS
func testCoversWorkedCases() {
    expect("1234567", .length)
}

// ==== malta-national-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Seven digits plus one suffix letter make eight characters.
    if s.count != 8 {
        return .length
    }
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    if isDigits(s[0..<7]) && Array("ABGHLMPZ".utf8).contains(s[7]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("0123456", .length)
    expect("A123456M", .structure)
}

// ==== malta-passport-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: seven digits. No check digit is applied because none is published.
    checkDigits(s, 7)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456", .length)
}

// ==== nederland-paspoort-nummer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Dutch passports and identity cards share one document-number layout.
    dutchDocumentNumber(s)
}
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters
/// (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
/// (else `Structure`). No check digit is published, so none is applied.
private func dutchDocumentNumber(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The document number is always nine characters.
    if s.count != 9 {
        return .length
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    let shape = isUpper(s[0..<2]) && isDigits(s[8...]) && !s.contains(UInt8(ascii: "O"))
    // Any deviation from that layout is a Structure error.
    if shape {
        return nil
    }
    return .structure
}
// TESTS
func testRejectsTheLetterO() {
    // The letter O is never used in a document number.
    expect("SPOCI2014", .structure)
    // The second character must be a letter, not a digit.
    expect("S1ECI2014", .structure)
    // The last character must be a digit.
    expect("SPECI201X", .structure)
}

func testCoversWorkedCases() {
    expect("SPECI201", .length)
}

// ==== nederland-identiteitskaart-nummer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Identity cards use the same document-number layout as Dutch passports.
    dutchDocumentNumber(s)
}
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters
/// (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
/// (else `Structure`). No check digit is published, so none is applied.
private func dutchDocumentNumber(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The document number is always nine characters.
    if s.count != 9 {
        return .length
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    let shape = isUpper(s[0..<2]) && isDigits(s[8...]) && !s.contains(UInt8(ascii: "O"))
    // Any deviation from that layout is a Structure error.
    if shape {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("IZR12345", .length)
    expect("0ZR123456", .structure)
}

// ==== pilipinas-philhealth-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    checkDigits(s, 12)
}
// TESTS
func testCoversWorkedCases() {
    expect("12345678901", .length)
}

// ==== hanguk-jumin-deungnok-beonho
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters), thirteen of them (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century: Int
    switch s[6] {
    case UInt8(ascii: "9"), UInt8(ascii: "0"):
        century = 1800
    case UInt8(ascii: "1"), UInt8(ascii: "2"), UInt8(ascii: "5"), UInt8(ascii: "6"):
        century = 1900
    default:
        century = 2000
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if isCalendarDate(century + field(s[0..<2]), field(s[2..<4]), field(s[4..<6])) {
        return nil
    }
    return .date
}
// TESTS
func testUsesTheCenturyDigit() {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", nil)
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", .date)
}

func testCoversWorkedCases() {
    expect("800101123456", .length)
}

// ==== misr-al-raqm-al-qawmi
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    let governorates = [
        1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
        33, 34, 35, 88,
    ]
    // Digits only (else Characters), fourteen of them (else Length).
    if let e = checkDigits(s, 14) {
        return e
    }
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    let century: Int
    switch s[0] {
    case UInt8(ascii: "2"):
        century = 1900
    case UInt8(ascii: "3"):
        century = 2000
    default:
        return .structure
    }
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if !isCalendarDate(century + field(s[1..<3]), field(s[3..<5]), field(s[5..<7])) {
        return .date
    }
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    if governorates.contains(field(s[7..<9])) {
        return nil
    }
    return .structure
}
// TESTS
func testChecksCenturyDateAndGovernorate() {
    // Century digit 1 is not issued.
    expect("19001011234567", .structure)
    // 30 February 1990 is not a real date.
    expect("29002301234567", .date)
    // Governorate 99 does not exist.
    expect("29001019934567", .structure)
}

func testCoversWorkedCases() {
    expect("2900101123456", .length)
}

// ==== viet-nam-can-cuoc-cong-dan
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: twelve digits. No check digit is applied because none is published.
    checkDigits(s, 12)
}
// TESTS
func testCoversWorkedCases() {
    expect("00108012345", .length)
}

// ==== pakistan-computerized-national-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters), thirteen of them (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (UInt8(ascii: "1")...UInt8(ascii: "7")).contains(s[0]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("352021234567", .length)
    expect("0520212345671", .structure)
}

// ==== colombia-cedula-de-ciudadania
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    checkDigits(s, 6, 7, 8, 9, 10)
}
// TESTS
func testCoversWorkedCases() {
    expect("10203040500", .length)
}

// ==== nigeria-national-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eleven digits. No check digit is applied because none is published.
    checkDigits(s, 11)
}
// TESTS
func testCoversWorkedCases() {
    expect("1234567890", .length)
}

// ==== peru-documento-nacional-de-identidad
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if !isUpperAlnum(s) {
        return .characters
    }
    // Eight digits alone, or eight digits plus the check character.
    if s.count != 8 && s.count != 9 {
        return .length
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if !isDigits(s[0..<8]) {
        return .characters
    }
    // Without the optional check character there is nothing more to verify.
    if s.count == 8 {
        return nil
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    let r = weightedSum(digitsOf(s[0..<8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11
    let check = s[8]
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if Array("65432110987".utf8)[r] == check || Array("KJIHGFEDCBA".utf8)[r] == check {
        return nil
    }
    return .checksum
}
// TESTS
func testAcceptsWithOrWithoutTheCheckCharacter() {
    // The bare eight-digit number has no check to fail.
    expect("10117410", nil)
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", nil)
    // A wrong check digit is rejected.
    expect("10117410-3", .checksum)
}

func testCoversWorkedCases() {
    expect("1011741020", .length)
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    checkDigits(s, 11)
}
extension __TYPE__ {
    /// Whether the cédula, separators ignored, passes the Luhn check. A failure is a warning,
    /// not a rejection: a few early numbers fail it and are still valid.
    ///
    /// ```swift
    /// __TYPE__.luhnCheckPasses("001-1391820-5") // true
    /// ```
    ///
    /// - Parameter value: The cédula as typed, with or without separators.
    /// - Returns: `true` when its compact form is all digits and passes the Luhn check.
    public static func luhnCheckPasses(_ value: String) -> Bool {
        // Strip the dashes, then run the standard Luhn check over all eleven digits.
        luhnValid(compactUnchecked(Array(value.utf8)))
    }
}
// TESTS
func testLuhnIsAdvisory() {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", nil)
    // The advisory check reports the Luhn failure.
    XCTAssertFalse(__TYPE__.luhnCheckPasses("001-1391820-4"))
    // The documented example passes, while empty or non-digit strings fail.
    XCTAssertTrue(__TYPE__.luhnCheckPasses("001-1391820-5"))
    XCTAssertFalse(__TYPE__.luhnCheckPasses(""))
    XCTAssertFalse(__TYPE__.luhnCheckPasses("001-1391820-A"))
}

func testCoversWorkedCases() {
    expect("0011391820", .length)
}

// ==== costa-rica-cedula-de-identidad
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    if let e = checkDigits(s, 9, 10) {
        return e
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    if s.count == 10 && s[0] != UInt8(ascii: "0") {
        return .structure
    }
    let rest = s.count == 10 ? s[1...] : s[...]
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if rest.first == UInt8(ascii: "0") {
        return .structure
    }
    return nil
}
/// Whether the Unicode scalar `r` is in the White_Space set, which is what Rust's str trim
/// removes.
private func isRustWhiteSpace(_ r: UInt32) -> Bool {
    switch r {
    case 0x09...0x0D, 0x20, 0x85, 0xA0, 0x1680, 0x2000...0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000:
        return true
    default:
        return false
    }
}
/// The UTF-8 bytes with leading and trailing White_Space removed, as Rust's str trim does.
/// The scalars are decoded from the bytes, so the cut always falls on a character boundary.
private func trimRustWhiteSpace(_ value: [UInt8]) -> ArraySlice<UInt8> {
    // start is the first byte of the first non-space character; end is just past the last one.
    var start = value.count
    var end = 0
    var i = 0
    while i < value.count {
        let b = value[i]
        // The length of the sequence and the payload bits of its lead byte.
        let (len, lead): (Int, UInt32)
        if b < 0x80 {
            (len, lead) = (1, UInt32(b))
        } else if b < 0xE0 {
            (len, lead) = (2, UInt32(b & 0x1F))
        } else if b < 0xF0 {
            (len, lead) = (3, UInt32(b & 0x0F))
        } else {
            (len, lead) = (4, UInt32(b & 0x07))
        }
        let next = min(i + len, value.count)
        var r = lead
        for c in value[(i + 1)..<next] {
            r = (r << 6) | UInt32(c & 0x3F)
        }
        if !isRustWhiteSpace(r) {
            start = min(start, i)
            end = next
        }
        i = next
    }
    if start >= end {
        return value[0..<0]
    }
    return value[start..<end]
}
/// Reads the dashed form P-TTTT-AAAA part by part, zero-padding the volume and entry; any
/// other form only loses its separators.
private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    let parts = trimRustWhiteSpace(value).split(separator: UInt8(ascii: "-"), omittingEmptySubsequences: false)
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if parts.count == 3 && parts.allSatisfy({ isDigits($0) }) && parts[0].count == 1 && parts[1].count <= 4 && parts[2].count <= 4 {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        let pad = { (p: ArraySlice<UInt8>) -> [UInt8] in
            [UInt8](repeating: UInt8(ascii: "0"), count: 4 - p.count) + p
        }
        return Array(parts[0]) + pad(parts[1]) + pad(parts[2])
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return stripSeparators(value)
}
// TESTS
func testReadsTheDashedForm() {
    // The dashed form with short parts is zero-padded to nine digits.
    sameBytes(__TYPE__.compact("1-613-584"), "106130584")
    // That padded form is then accepted.
    expect("1-613-584", nil)
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    sameBytes(__TYPE__.compact("\u{a0}1-613-584\u{3000}"), "106130584")
    expect("\u{a0}1-613-584\u{3000}", nil)
    expect("\u{1c}1-613-584", .characters)
    // The ten-digit form with a leading zero is accepted.
    expect("0106130584", nil)
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", .structure)
}

func testCoversWorkedCases() {
    expect("10613058", .length)
}

// ==== guatemala-codigo-unico-de-identificacion
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    let municipalities = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17]
    // Digits only (else Characters), thirteen of them (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    let department = field(s[9..<11])
    let municipality = field(s[11..<13])
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if department < 1 || department > municipalities.count {
        return .structure
    }
    let count = municipalities[department - 1]
    // The municipality must be 01 up to that department's count, else Structure.
    if municipality >= 1 && municipality <= count {
        return nil
    }
    return .structure
}
// TESTS
func testChecksDepartmentAndMunicipality() {
    // Department 23 does not exist.
    expect("2643138602301", .structure)
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", .structure)
    // Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", nil)
}

func testCoversWorkedCases() {
    expect("264313860010", .length)
}

// ==== mauritius-national-identity-card-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
    // Only the first 17 entries (0-9, A-G) can appear as a check character.
    let alphabet = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ".utf8)
    // Only digits and upper-case letters may appear.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if s.count != 14 {
        return .length
    }
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if !isUpper(s[0..<1]) || !isDigits(s[1..<13]) {
        return .structure
    }
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if !isMonthDay(field(s[3..<5]), field(s[1..<3])) {
        return .date
    }
    // Value of a character: its index in the alphabet (always found, since s is upper alnum).
    let value = { (c: UInt8) -> Int in alphabet.firstIndex(of: c) ?? 0 }
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    var sum = 0
    for i in 0..<13 {
        sum += value(s[i]) * (14 - i)
    }
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    let index = (17 - sum % 17) % 17
    // The last character (position 13) must be the alphabet entry at index, else a Checksum
    // error.
    if alphabet[index] == s[13] {
        return nil
    }
    return .checksum
}
// TESTS
func testChecksDateAndCheckCharacter() {
    // A wrong check character is rejected.
    expect("J0101801234566", .checksum)
    // Day 32 is not a real day of the month.
    expect("J3201801234565", .date)
}

func testCoversWorkedCases() {
    expect("J010180123456", .length)
    expect("00101801234565", .structure)
}

// ==== ghana-card-personal-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if !(12...14).contains(s.count) {
        return .length
    }
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    if isUpper(s[0..<3]) && isDigits(s[3..<(s.count - 1)]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("00000000000000000000", .length)
    expect("0HA1234567891", .structure)
}

// ==== ityopya-fayda-identification-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: twelve digits. No check digit is applied because none is published.
    checkDigits(s, 12)
}
// TESTS
func testCoversWorkedCases() {
    expect("12345678901", .length)
}

// ==== bangladesh-national-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    checkDigits(s, 10, 13, 17)
}
// TESTS
func testCoversWorkedCases() {
    expect("123456789", .length)
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters), fourteen of them (else Length).
    if let e = checkDigits(s, 14) {
        return e
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (UInt8(ascii: "1")...UInt8(ascii: "6")).contains(s[0]) {
        return nil
    }
    return .structure
}
// TESTS
func testCoversWorkedCases() {
    expect("3123456789012", .length)
    expect("01234567890123", .structure)
}

// ==== sri-lanka-national-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if !isUpperAlnum(s) {
        return .characters
    }
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    let day: Int
    if s.count == 10 && isDigits(s[0..<9]) && (s[9] == UInt8(ascii: "V") || s[9] == UInt8(ascii: "X")) {
        day = field(s[2..<5])
    } else if s.count == 12 && isDigits(s) {
        day = field(s[4..<7])
    } else if s.count == 10 || s.count == 12 {
        return .structure
    } else {
        return .length
    }
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    if (1...366).contains(day) || (501...866).contains(day) {
        return nil
    }
    return .date
}
// TESTS
func testAcceptsBothForms() {
    // The twelve-digit form issued since 2016.
    expect("197419202757", nil)
    // Day 399 falls between the male and female ranges.
    expect("743992757V", .date)
    // The old form must end in V or X.
    expect("742192757Q", .structure)
}

func testCoversWorkedCases() {
    expect("742192757", .length)
}
