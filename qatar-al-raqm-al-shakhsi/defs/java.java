// ==== qatar-al-raqm-al-shakhsi
private static ErrorKind validateCompact(String s) {
    // A QID is eleven digits.
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    char century = s.charAt(0);
    return century == '2' || century == '3' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("2856341234", ErrorKind.LENGTH);
    expect("18563412345", ErrorKind.STRUCTURE);
}
