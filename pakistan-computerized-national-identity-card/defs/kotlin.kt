// ==== pakistan-computerized-national-identity-card
private fun validateCompact(s: String): ErrorKind? {
    // Digits only (else Characters), thirteen of them (else Length).
    checkDigits(s, 13)?.let { return it }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    return if (s[0] in '1'..'7') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("352021234567", ErrorKind.LENGTH)
    expect("0520212345671", ErrorKind.STRUCTURE)
}
