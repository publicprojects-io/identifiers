// ==== bharat-ayushman-bharat-health-account-number
private fun validateCompact(s: String): ErrorKind? {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, 14)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("1234567890123", ErrorKind.LENGTH)
}
