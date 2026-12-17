// ==== france-numero-d-identification-au-repertoire
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if s.isEmpty || !s.allSatisfy({ ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) || $0 == UInt8(ascii: "A") || $0 == UInt8(ascii: "B") }) {
        return .characters
    }
    // Thirteen-character body plus a two-digit key.
    if s.count != 15 {
        return .length
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    let department = s[5..<7]
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if !isDigits(s[..<5])
        || !(isDigits(department) || department.elementsEqual("2A".utf8) || department.elementsEqual("2B".utf8))
        || !isDigits(s[7...]) {
        return .structure
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    // Only the department can hold a letter at this point, so only it needs replacing.
    var dep = Array(department)
    if dep.elementsEqual("2A".utf8) {
        dep = Array("19".utf8)
    } else if dep.elementsEqual("2B".utf8) {
        dep = Array("18".utf8)
    }
    let body = Array(s[..<5]) + dep + Array(s[7..<13])
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    return 97 - modulo(body, 97) == Int(number(s[13...])) ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("A55081416802538", .structure)
    expect("055081416802538", .checksum)
}
