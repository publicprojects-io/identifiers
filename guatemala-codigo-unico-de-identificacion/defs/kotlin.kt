// ==== guatemala-codigo-unico-de-identificacion
// Number of municipalities in each of the 22 departments, indexed by department code
// minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
private val MUNICIPALITIES = intArrayOf(17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17)
private fun validateCompact(s: String): ErrorKind? {
    // Digits only (else Characters), thirteen of them (else Length).
    checkDigits(s, 13)?.let { return it }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    val department = field(s.substring(9, 11))
    val municipality = field(s.substring(11, 13))
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > MUNICIPALITIES.size) {
        return ErrorKind.STRUCTURE
    }
    val count = MUNICIPALITIES[department - 1]
    // The municipality must be 01 up to that department's count, else Structure.
    return if (municipality in 1..count) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun checksDepartmentAndMunicipality() {
    // Department 23 does not exist.
    expect("2643138602301", ErrorKind.STRUCTURE)
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", ErrorKind.STRUCTURE)
    // Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", null)
}

@Test
fun coversWorkedCases() {
    expect("264313860010", ErrorKind.LENGTH)
}
