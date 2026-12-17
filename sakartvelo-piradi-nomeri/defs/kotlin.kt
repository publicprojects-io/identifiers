// ==== sakartvelo-piradi-nomeri
private fun validateCompact(s: String): ErrorKind? {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, 11)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0100101234", ErrorKind.LENGTH)
}
