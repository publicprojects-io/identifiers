// ==== pilipinas-philsys-card-number
private static ErrorKind validateCompact(String s) {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, 16);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456789012", ErrorKind.LENGTH);
}
