// ==== pakistan-computerized-national-identity-card
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters), thirteen of them (else Length).
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    char first = s.charAt(0);
    return first >= '1' && first <= '7' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("352021234567", ErrorKind.LENGTH);
    expect("0520212345671", ErrorKind.STRUCTURE);
}
