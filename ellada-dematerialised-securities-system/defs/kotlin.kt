// ==== ellada-dematerialised-securities-system
private fun validateCompact(s: String): ErrorKind? {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, 10)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("123456789", ErrorKind.LENGTH)
}
