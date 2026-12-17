// ==== sverige-personnummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), ten or twelve of them (else LENGTH).
    checkDigits(s, 10, 12)?.let { return it }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    val ten = if (s.length == 12) s.substring(2) else s
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    val mm = field(ten.substring(2, 4))
    var dd = field(ten.substring(4, 6))
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) {
        dd -= 60
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    val dateOk = if (s.length == 12) {
        isCalendarDate(field(s.substring(0, 4)), mm, dd)
    } else {
        mm in 1..12 && dd in 1..31
    }
    // An impossible date is reported as DATE.
    if (!dateOk) {
        return ErrorKind.DATE
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return if (luhnValid(ten)) null else ErrorKind.CHECKSUM
}
/** Separators and "+" removed; see [compact]. */
private fun compactUnchecked(value: String): String {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    return stripSeparators(value).replace("+", "")
}
// TESTS
@Test
fun checksPlusCoordinationAndLeapYears() {
    expect("811218+9876", null)
    expect("811278-9873", null)
    expect("20000229-2399", null)
    expect("19000229-2399", ErrorKind.DATE)
    expect("19811218-9877", ErrorKind.CHECKSUM)
}
