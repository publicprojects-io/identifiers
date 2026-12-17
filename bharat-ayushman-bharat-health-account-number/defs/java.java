// ==== bharat-ayushman-bharat-health-account-number
private static ErrorKind validateCompact(String s) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, 14);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1234567890123", ErrorKind.LENGTH);
}
