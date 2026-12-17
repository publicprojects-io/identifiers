// ==== south-africa-identity-number
private fun validateCompact(s: String): ErrorKind? {
    // A South African ID number is thirteen digits.
    checkDigits(s, 13)?.let { return it }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6)))) {
        return ErrorKind.DATE
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] != '0' && s[10] != '1') {
        return ErrorKind.STRUCTURE
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("8001015009287", ErrorKind.STRUCTURE)
}
