// ==== lietuva-pasas
private static ErrorKind validateCompact(String s) {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, 8);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1234567", ErrorKind.LENGTH);
}
