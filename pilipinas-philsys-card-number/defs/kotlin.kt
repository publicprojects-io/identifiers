// ==== pilipinas-philsys-card-number
private fun validateCompact(s: String): ErrorKind? {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, 16)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("123456789012", ErrorKind.LENGTH)
}
