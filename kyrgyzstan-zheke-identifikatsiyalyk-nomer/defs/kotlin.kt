// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private fun validateCompact(s: String): ErrorKind? {
    // A personal identification number (PIN) is fourteen digits.
    checkDigits(s, 14)?.let { return it }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return ErrorKind.STRUCTURE
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return if (isCalendarDate(field(s.substring(5, 9)), field(s.substring(3, 5)), field(s.substring(1, 3)))) {
        null
    } else {
        ErrorKind.DATE
    }
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("2150119901001", ErrorKind.LENGTH)
    expect("01501199010012", ErrorKind.STRUCTURE)
    expect("23002199010012", ErrorKind.DATE)
    expect("12902200050011", null)
}
