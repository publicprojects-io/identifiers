// ==== colombia-cedula-de-ciudadania
private static ErrorKind validateCompact(String s) {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return checkDigits(s, 6, 7, 8, 9, 10);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("10203040500", ErrorKind.LENGTH);
}
