// ==== slovenija-emso
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    checkDigits(s, 13)?.let { return it }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    val d = digitsOf(s)
    // Positions 5-7 are the last three digits of the year of birth.
    val yyy = field(s.substring(4, 7))
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    val year = if (yyy < 100) 2000 + yyy else 1000 + yyy
    // Positions 3-4 month and 1-2 day; the full date must exist (else DATE).
    if (!isCalendarDate(year, field(s.substring(2, 4)), field(s.substring(0, 2)))) {
        return ErrorKind.DATE
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    val n = 11 - weightedSum(d, intArrayOf(7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2)) % 11
    val check = if (n == 11) 0 else n
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are CHECKSUM.
    return if (check != 10 && check == d[12]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksMillenniumYearAndUnissuedTen() {
    expect("2902000500004", null)
    expect("0101006500030", null)
    expect("0101006500090", ErrorKind.CHECKSUM)
    expect("2902900500004", ErrorKind.DATE)
}
