// ==== pilipinas-philhealth-identification-number
private static ErrorKind validateCompact(String s) {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return checkDigits(s, 12);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("12345678901", ErrorKind.LENGTH);
}
