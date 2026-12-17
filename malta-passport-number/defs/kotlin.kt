// ==== malta-passport-number
private fun validateCompact(s: String): ErrorKind? {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, 7)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("123456", ErrorKind.LENGTH)
}
