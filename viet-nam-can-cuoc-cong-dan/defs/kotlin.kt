// ==== viet-nam-can-cuoc-cong-dan
private fun validateCompact(s: String): ErrorKind? {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, 12)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("00108012345", ErrorKind.LENGTH)
}
