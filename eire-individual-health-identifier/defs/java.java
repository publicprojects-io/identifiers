// ==== eire-individual-health-identifier
private static ErrorKind validateCompact(String s) {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return checkDigits(s, 10);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456789", ErrorKind.LENGTH);
}
