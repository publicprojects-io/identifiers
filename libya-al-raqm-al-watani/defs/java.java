// ==== libya-al-raqm-al-watani
private static ErrorKind validateCompact(String s) {
    // A national number is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    char sex = s.charAt(0);
    if (sex != '1' && sex != '2') {
        return ErrorKind.STRUCTURE;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    int year = field(s.substring(1, 5));
    return year >= 1900 && year <= 2099 ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("11980001234", ErrorKind.LENGTH);
    expect("319800012345", ErrorKind.STRUCTURE);
    expect("118800012345", ErrorKind.STRUCTURE);
    expect("220050012345", null);
}
