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
