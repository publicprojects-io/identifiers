// ==== norge-fodselsnummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    val d = digitsOf(s)
    // Positions 1-2 are the day and 3-4 the month of birth.
    var day = field(s.substring(0, 2))
    var month = field(s.substring(2, 4))
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) {
        day -= 40
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) {
        month -= 40
    }
    // Positions 5-6 are the year within the century.
    val yy = field(s.substring(4, 6))
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    val serial = field(s.substring(6, 9))
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as DATE.
    val century = when {
        serial < 500 -> 1900
        serial < 750 && yy >= 54 -> 1800
        serial >= 900 && yy >= 40 -> 1900
        yy < 40 -> 2000
        else -> return ErrorKind.DATE
    }
    // The resulting full date must exist, leap years included (else DATE).
    if (!isCalendarDate(century + yy, month, day)) {
        return ErrorKind.DATE
    }
    // The first check digit (position 10) covers the nine date and individual digits.
    val k1 = modulus11Check(d, intArrayOf(3, 7, 6, 1, 8, 9, 4, 5, 2))
    // The second check digit (position 11) covers those nine plus the first check digit.
    val k2 = modulus11Check(d, intArrayOf(5, 4, 3, 2, 7, 6, 5, 4, 3, 2))
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (CHECKSUM).
    if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10) {
        return null
    }
    return ErrorKind.CHECKSUM
}
/**
 * Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is written as
 * 0. A result of 10 is kept as 10 so it can be rejected by the caller.
 */
private fun modulus11Check(d: IntArray, weights: IntArray): Int {
    val n = 11 - weightedSum(d, weights) % 11
    return if (n == 11) 0 else n
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("81010750160", ErrorKind.DATE)
    expect("11010750160", ErrorKind.CHECKSUM)
}
