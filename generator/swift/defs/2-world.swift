// ==== canada-social-insurance-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if let e = checkDigits(s, 9) {
        return e
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhnValid(s) ? nil : .checksum
}
// TESTS
func testChecksLuhnDigit() {
    expect("046 454 286", nil)
    expect("046 454 287", .checksum)
}

// ==== australia-tax-file-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if let e = checkDigits(s, 9) {
        return e
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    return weightedSum(digitsOf(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 == 0 ? nil : .checksum
}
// TESTS
func testChecksNineDigitWeights() {
    expect("123 456 782", nil)
    expect("123 456 78", .length)
    expect("123 456 783", .checksum)
}

// ==== bharat-aadhaar
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An Aadhaar number is always twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if s[0] == UInt8(ascii: "0") || s[0] == UInt8(ascii: "1") {
        return .structure
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeffValid(s) ? nil : .checksum
}
// TESTS
func testRejectsALeadingOneAndAWrongCheck() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", .structure)
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", .checksum)
}

// ==== chile-rol-unico-nacional
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    let shape = !s.isEmpty
        && s[..<(s.count - 1)].allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
        && ((s[s.count - 1] >= UInt8(ascii: "0") && s[s.count - 1] <= UInt8(ascii: "9"))
            || s[s.count - 1] == UInt8(ascii: "K"))
    // Any other character (a lower-case k included) is reported as Characters.
    if !shape {
        return .characters
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if !(2...9).contains(s.count) {
        return .length
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    var sum = 0
    for (i, n) in digitsOf(s[..<(s.count - 1)]).reversed().enumerated() {
        sum += n * (2 + i % 6)
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    let expected: UInt8
    switch 11 - sum % 11 {
    case 11:
        expected = UInt8(ascii: "0")
    case 10:
        expected = UInt8(ascii: "K")
    case let n:
        expected = UInt8(ascii: "0") + UInt8(n)
    }
    // The computed character must equal the last character as given, else Checksum.
    return expected == s[s.count - 1] ? nil : .checksum
}
// TESTS
func testChecksShortBodyAndKOrZeroCheck() {
    expect("1-9", nil)
    expect("100008-K", nil)
    expect("100002-0", nil)
    expect("100008-k", .characters)
    expect("12.345.678-0", .checksum)
}

// ==== uruguay-cedula-de-identidad
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    if let e = checkDigits(s, 7, 8) {
        return e
    }
    // The body is everything but the last (check) digit.
    var body = digitsOf(s[..<(s.count - 1)])
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    while body.count < 7 {
        body.insert(0, at: 0)
    }
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    let check = (10 - weightedSum(body, [2, 9, 8, 7, 6, 3, 4]) % 10) % 10
    // Compare with the last digit as given; a mismatch is Checksum.
    return check == Int(number(s[(s.count - 1)...])) ? nil : .checksum
}
// TESTS
func testChecksSixAndSevenDigitBodies() {
    expect("1.234.567-2", nil)
    expect("123.456-1", nil)
    expect("123.456-2", .checksum)
}

// ==== ecuador-cedula-de-identidad
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A cédula is exactly ten digits.
    if let e = checkDigits(s, 10) {
        return e
    }
    let d = digitsOf(s)
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    let province = field(s[0..<2])
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if !((1...24).contains(province) || province == 30) || d[2] > 5 {
        return .structure
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    var sum = 0
    for i in 0..<9 {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        let product = d[i] * (i % 2 == 0 ? 2 : 1)
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - sum % 10) % 10 == d[9] ? nil : .checksum
}
// TESTS
func testChecksProvinceAbroadAndPersonDigit() {
    expect("1710034065", nil)
    expect("3010034068", nil)
    expect("2510034065", .structure)
    expect("1760034065", .structure)
    expect("1710034066", .checksum)
}

// ==== argentina-codigo-unico-de-identificacion-laboral
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    if let e = checkDigits(s, 11) {
        return e
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if ![20, 23, 24, 27, 30, 33, 34].contains(field(s[0..<2])) {
        return .structure
    }
    let d = digitsOf(s)
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    var check = 11 - weightedSum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11
    if check == 11 {
        check = 0
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("2012345678", .length)
    expect("00123456786", .structure)
    expect("30123456786", .checksum)
}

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

// ==== south-africa-identity-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A South African ID number is thirteen digits.
    if let e = checkDigits(s, 13) {
        return e
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if !isMonthDay(field(s[2..<4]), field(s[4..<6])) {
        return .date
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if s[10] != UInt8(ascii: "0") && s[10] != UInt8(ascii: "1") {
        return .structure
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return luhnValid(s) ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("8001015009287", .structure)
}

// ==== singapore-national-registration-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if !isUpperAlnum(s) {
        return .characters
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if s.count != 9 {
        return .length
    }
    let b = s
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if !Array("STFG".utf8).contains(b[0]) || !isDigits(s[1..<8]) || !(b[8] >= UInt8(ascii: "A") && b[8] <= UInt8(ascii: "Z")) {
        return .structure
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    let offset = b[0] == UInt8(ascii: "T") || b[0] == UInt8(ascii: "G") ? 4 : 0
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    let sum = weightedSum(digitsOf(s[1..<8]), [2, 7, 6, 5, 4, 3, 2]) + offset
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    let table = Array((b[0] == UInt8(ascii: "S") || b[0] == UInt8(ascii: "T") ? "JZIHGFEDCBA" : "XWUTRQPNMLK").utf8)
    // The looked-up letter must equal the ninth character, else Checksum.
    return table[sum % 11] == b[8] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("S1234567", .length)
    expect("01234567D", .structure)
    expect("F1234567D", .checksum)
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only upper-case letters and digits occur; anything else is Characters.
    if !isUpperAlnum(s) {
        return .characters
    }
    // One letter and nine digits: ten characters.
    if s.count != 10 {
        return .length
    }
    let b = s
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if !(b[0] >= UInt8(ascii: "A") && b[0] <= UInt8(ascii: "Z")) || !Array("1289".utf8).contains(b[1]) || !isDigits(s[1...]) {
        return .structure
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    let letters = Array("ABCDEFGHJKLMNPQRSTUVXYWZIO".utf8)
    // The two-digit code for the first letter (its index in that order plus 10).
    let code = (letters.firstIndex(of: b[0]) ?? 0) + 10
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    let d = digitsOf(s[1...])
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    let sum = code / 10 + code % 10 * 9 + weightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 == 0 ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("0123456789", .structure)
    expect("B123456789", .checksum)
}

// ==== nihon-kojin-bango
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An Individual Number (My Number) is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    let sum = weightedSum(digitsOf(s[0..<11]).reversed(), [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
    let remainder = sum % 11
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    let check = remainder <= 1 ? 0 : 11 - remainder
    // The twelfth digit must equal the computed check, else Checksum.
    return check == Int(number(s[11...])) ? nil : .checksum
}
// TESTS
func testChecksRemaindersZeroAndOne() {
    expect("1234 5678 9018", nil)
    expect("100000000080", nil)
    expect("100000000030", nil)
    expect("1234 5678 9019", .checksum)
}

// ==== zhongguo-jumin-shenfenzheng-haoma
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    let b = s
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    let shape = !b.isEmpty
        && b[..<(b.count - 1)].allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
        && ((b[b.count - 1] >= UInt8(ascii: "0") && b[b.count - 1] <= UInt8(ascii: "9"))
            || b[b.count - 1] == UInt8(ascii: "X"))
    if !shape {
        return .characters
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if b.count != 18 {
        return .length
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if !isCalendarDate(field(s[6..<10]), field(s[10..<12]), field(s[12..<14])) {
        return .date
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    // The weighted sum modulo 11 selects the check character.
    let index = weightedSum(digitsOf(s[0..<17]), weights) % 11
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return Array("10X98765432".utf8)[index] == b[17] ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // The number has no separators to strip, so the value is used exactly as given.
    value
}
// TESTS
func testCoversWorkedCases() {
    expect("01010519491231002X", .checksum)
}

func testChecksCheckXAndLeapYears() {
    expect("11010519491231002X", nil)
    expect("110105200002290021", nil)
    expect("11010519000229002X", .date)
    expect("11010519491231002x", .characters)
    expect("110105491231002", .length)
}

// ==== yisrael-teudat-zehut
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The full nine-digit form, including leading zeros, is required.
    if let e = checkDigits(s, 9) {
        return e
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    var total = 0
    for (i, n) in digitsOf(s).enumerated() {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        let product = n * (i % 2 == 0 ? 1 : 2)
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? nil : .checksum
}
// TESTS
func testChecksNineDigitsAndLuhn() {
    expect("000000018", nil)
    expect("18", .length)
    expect("000000019", .checksum)
}

// ==== iran-kod-e-melli
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A national code is ten digits (the first three identify the issuing office).
    if let e = checkDigits(s, 10) {
        return e
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if s.allSatisfy({ $0 == s[0] }) {
        return .structure
    }
    let d = digitsOf(s)
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    let remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    let check = remainder < 2 ? remainder : 11 - remainder
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? nil : .checksum
}
// TESTS
func testChecksRepeatedDigitsAndLowRemainders() {
    expect("0499370899", nil)
    expect("0499370090", nil)
    expect("0499370041", nil)
    expect("1111111111", .structure)
    expect("0499370890", .checksum)
}

// ==== al-imarat-raqm-al-huwiyah
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    if let e = checkDigits(s, 15) {
        return e
    }
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if !s[0..<3].elementsEqual("784".utf8) {
        return .structure
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("084198012345678", .structure)
    expect("784098012345678", .checksum)
}

// ==== hong-kong-identity-card
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if !isUpperAlnum(s) {
        return .characters
    }
    // The number of leading letters: one for most cards, two for some later series.
    var letters = 0
    while letters < s.count && s[letters] >= UInt8(ascii: "A") && s[letters] <= UInt8(ascii: "Z") {
        letters += 1
    }
    let b = s
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    let shape = (1...2).contains(letters)
        && b.count == letters + 7
        && isDigits(s[letters..<(letters + 6)])
        && ((b[b.count - 1] >= UInt8(ascii: "0") && b[b.count - 1] <= UInt8(ascii: "9"))
            || b[b.count - 1] == UInt8(ascii: "A"))
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if !shape {
        return (8...9).contains(b.count) ? .structure : .length
    }
    // Letter values: A is 10 through Z at 35.
    func letter(_ c: UInt8) -> Int {
        Int(c) - 65 + 10
    }
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. b[letters - 1] is the last
    // letter.
    var values = [letters == 1 ? 36 : letter(b[0]), letter(b[letters - 1])]
    // Then the six digits, giving eight values in all.
    values.append(contentsOf: digitsOf(s[letters..<(letters + 6)]))
    // The eight values are weighted 9 down to 2 from the left.
    let sum = weightedSum(values, [9, 8, 7, 6, 5, 4, 3, 2])
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    let expected: UInt8
    switch 11 - sum % 11 {
    case 11:
        expected = UInt8(ascii: "0")
    case 10:
        expected = UInt8(ascii: "A")
    case let n:
        expected = UInt8(ascii: "0") + UInt8(n)
    }
    // The computed character must equal the last character, else Checksum.
    return expected == b[b.count - 1] ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    stripSeparators(value).filter { $0 != UInt8(ascii: "(") && $0 != UInt8(ascii: ")") }
}
// TESTS
func testChecksOneAndTwoLetterPrefixes() {
    expect("A123456(3)", nil)
    expect("AB123402(A)", nil)
    expect("A123404(0)", nil)
    expect("ABC12345(6)", .structure)
    expect("A123456(B)", .structure)
    expect("A123456(4)", .checksum)
}

// ==== prathet-thai-lek-prajam-tua-prachachon
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    if let e = checkDigits(s, 13) {
        return e
    }
    let d = digitsOf(s)
    // The first twelve digits are weighted 13 down to 2 from the left.
    let sum = weightedSum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - sum % 11) % 10 == d[12] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("0101700203514", .checksum)
}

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

// ==== united-states-social-security-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An SSN is nine digits.
    if let e = checkDigits(s, 9) {
        return e
    }
    // Digits 1-3 are the area number.
    let area = field(s[0..<3])
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if area == 0 || area == 666 || area >= 900 || s[3..<5].elementsEqual("00".utf8) || s[5...].elementsEqual("0000".utf8) {
        return .structure
    }
    return nil
}
// TESTS
func testChecksExcludedAreaGroupAndSerial() {
    expect("123-45-6789", nil)
    expect("000-45-6789", .structure)
    expect("666-45-6789", .structure)
    expect("900-45-6789", .structure)
    expect("123-00-6789", .structure)
    expect("123-45-0000", .structure)
}

// ==== qazaqstan-zheke-saikestendiru-nomiri
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An IIN is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    let d = digitsOf(s)
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if !(1...6).contains(d[6]) {
        return .structure
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    let century = 1800 + (d[6] - 1) / 2 * 100
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if !isCalendarDate(century + field(s[0..<2]), field(s[2..<4]), field(s[4..<6])) {
        return .date
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    var check = weightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if check == 10 {
        check = weightedSum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check != 10 && check == d[11] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("050101300016", .checksum)
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    if let e = checkDigits(s, 10) {
        return e
    }
    // Signed integers, because the first weight is negative (Swift's Int is already signed).
    let d = digitsOf(s)
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (only nine weights are given).
    let sum = weightedSum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7])
    // The Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return ((sum % 11) + 11) % 11 % 10 == d[9] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("300632185", .length)
    expect("0006321856", .checksum)
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Both the national ID and the iqama are ten digits.
    if let e = checkDigits(s, 10) {
        return e
    }
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if s[0] != UInt8(ascii: "1") && s[0] != UInt8(ascii: "2") {
        return .structure
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("0000000008", .structure)
    expect("2000000008", .checksum)
}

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
