// ==== romania-cod-numeric-personal
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    checkDigits(s, 13)?.let { return it }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    val d = digitsOf(s)
    // The first digit is 1-9; 0 is never used (STRUCTURE).
    if (d[0] == 0) {
        return ErrorKind.STRUCTURE
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is STRUCTURE.
    val county = field(s.substring(7, 9))
    if (!(county in 1..46 || county == 51 || county == 52)) {
        return ErrorKind.STRUCTURE
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    val month = field(s.substring(3, 5))
    val day = field(s.substring(5, 7))
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded (0 here).
    val century = when (d[0]) {
        1, 2 -> 1900
        3, 4 -> 1800
        5, 6 -> 2000
        else -> 0
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    val dateOk = if (century != 0) {
        isCalendarDate(century + field(s.substring(1, 3)), month, day)
    } else {
        isMonthDay(month, day)
    }
    // An impossible date is reported as DATE.
    if (!dateOk) {
        return ErrorKind.DATE
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    val remainder = weightedSum(d, intArrayOf(2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9)) % 11
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else CHECKSUM).
    return if ((if (remainder == 10) 1 else remainder) == d[12]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksCountiesForeignersAndRemainderTen() {
    expect("5000229510010", null)
    expect("7990229010012", null)
    expect("1800101010041", null)
    expect("0800101221144", ErrorKind.STRUCTURE)
    expect("1800101471144", ErrorKind.STRUCTURE)
    expect("3000229010010", ErrorKind.DATE)
    expect("1800101221145", ErrorKind.CHECKSUM)
}
