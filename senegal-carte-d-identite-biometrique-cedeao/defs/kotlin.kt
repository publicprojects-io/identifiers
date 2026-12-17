// ==== senegal-carte-d-identite-biometrique-cedeao
private fun validateCompact(s: String): ErrorKind? {
    // A card number is seventeen digits.
    checkDigits(s, 17)?.let { return it }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return ErrorKind.STRUCTURE
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    return if (isCalendarDate(field(s.substring(3, 7)), field(s.substring(7, 9)), field(s.substring(9, 11)))) {
        null
    } else {
        ErrorKind.DATE
    }
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("1011980011512345", ErrorKind.LENGTH)
    expect("30119800115123456", ErrorKind.STRUCTURE)
    expect("10119800230123456", ErrorKind.DATE)
    expect("21420000229000011", null)
}
