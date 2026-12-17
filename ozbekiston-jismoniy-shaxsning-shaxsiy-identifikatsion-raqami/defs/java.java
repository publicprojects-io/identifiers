// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters), fourteen of them (else Length).
    ErrorKind shape = checkDigits(s, 14);
    if (shape != null) {
        return shape;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    char first = s.charAt(0);
    return first >= '1' && first <= '6' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("3123456789012", ErrorKind.LENGTH);
    expect("01234567890123", ErrorKind.STRUCTURE);
}
