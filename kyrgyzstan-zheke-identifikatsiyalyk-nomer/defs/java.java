// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private static ErrorKind validateCompact(String s) {
    // A personal identification number (PIN) is fourteen digits.
    ErrorKind shape = checkDigits(s, 14);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    char sex = s.charAt(0);
    if (sex != '1' && sex != '2') {
        return ErrorKind.STRUCTURE;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return isCalendarDate(field(s.substring(5, 9)), field(s.substring(3, 5)), field(s.substring(1, 3))) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("2150119901001", ErrorKind.LENGTH);
    expect("01501199010012", ErrorKind.STRUCTURE);
    expect("23002199010012", ErrorKind.DATE);
    expect("12902200050011", null);
}
