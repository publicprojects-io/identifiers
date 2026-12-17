// ==== senegal-carte-d-identite-biometrique-cedeao
private static ErrorKind validateCompact(String s) {
    // A card number is seventeen digits.
    ErrorKind shape = checkDigits(s, 17);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    char sex = s.charAt(0);
    if (sex != '1' && sex != '2') {
        return ErrorKind.STRUCTURE;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    return isCalendarDate(field(s.substring(3, 7)), field(s.substring(7, 9)), field(s.substring(9, 11))) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1011980011512345", ErrorKind.LENGTH);
    expect("30119800115123456", ErrorKind.STRUCTURE);
    expect("10119800230123456", ErrorKind.DATE);
    expect("21420000229000011", null);
}
