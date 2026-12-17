// ==== malta-passport-number
private static ErrorKind validateCompact(String s) {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, 7);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456", ErrorKind.LENGTH);
}
