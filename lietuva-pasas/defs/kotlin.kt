// ==== lietuva-pasas
private fun validateCompact(s: String): ErrorKind? {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, 8)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("1234567", ErrorKind.LENGTH)
}
