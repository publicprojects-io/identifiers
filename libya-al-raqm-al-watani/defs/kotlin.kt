// ==== libya-al-raqm-al-watani
private fun validateCompact(s: String): ErrorKind? {
    // A national number is twelve digits.
    checkDigits(s, 12)?.let { return it }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return ErrorKind.STRUCTURE
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    return if (field(s.substring(1, 5)) in 1900..2099) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("11980001234", ErrorKind.LENGTH)
    expect("319800012345", ErrorKind.STRUCTURE)
    expect("118800012345", ErrorKind.STRUCTURE)
    expect("220050012345", null)
}
