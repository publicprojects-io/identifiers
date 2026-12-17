// ==== al-kuwayt-al-raqm-al-madani
private fun validateCompact(s: String): ErrorKind? {
    // A Civil ID number is twelve digits.
    checkDigits(s, 12)?.let { return it }
    val d = digitsOf(s)
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d[0] !in 2..3) {
        return ErrorKind.STRUCTURE
    }
    // Map 2 to 1900 and 3 to 2000.
    val century = 1700 + d[0] * 100
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s.substring(1, 3)), field(s.substring(3, 5)), field(s.substring(5, 7)))) {
        return ErrorKind.DATE
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    val check = 11 - weightedSum(d, intArrayOf(2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2)) % 11
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return if (check < 10 && check == d[11]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("29001150123", ErrorKind.LENGTH)
    expect("190011501239", ErrorKind.STRUCTURE)
    expect("290013501239", ErrorKind.DATE)
    expect("290011501238", ErrorKind.CHECKSUM)
    expect("290011501247", null)
    expect("000000000027", ErrorKind.STRUCTURE)
}
