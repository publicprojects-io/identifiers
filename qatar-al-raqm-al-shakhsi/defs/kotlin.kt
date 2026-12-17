// ==== qatar-al-raqm-al-shakhsi
private fun validateCompact(s: String): ErrorKind? {
    // A QID is eleven digits.
    checkDigits(s, 11)?.let { return it }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    return if (s[0] == '2' || s[0] == '3') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("2856341234", ErrorKind.LENGTH)
    expect("18563412345", ErrorKind.STRUCTURE)
}
