// ==== viet-nam-can-cuoc-cong-dan
private static ErrorKind validateCompact(String s) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, 12);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("00108012345", ErrorKind.LENGTH);
}
