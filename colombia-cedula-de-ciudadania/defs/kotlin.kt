// ==== colombia-cedula-de-ciudadania
private fun validateCompact(s: String): ErrorKind? {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return checkDigits(s, 6, 7, 8, 9, 10)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("10203040500", ErrorKind.LENGTH)
}
