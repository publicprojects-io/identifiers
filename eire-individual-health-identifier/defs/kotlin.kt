// ==== eire-individual-health-identifier
private fun validateCompact(s: String): ErrorKind? {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return checkDigits(s, 10)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("123456789", ErrorKind.LENGTH)
}
