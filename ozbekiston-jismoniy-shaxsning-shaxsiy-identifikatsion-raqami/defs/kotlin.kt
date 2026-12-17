// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private fun validateCompact(s: String): ErrorKind? {
    // Digits only (else Characters), fourteen of them (else Length).
    checkDigits(s, 14)?.let { return it }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    return if (s[0] in '1'..'6') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("3123456789012", ErrorKind.LENGTH)
    expect("01234567890123", ErrorKind.STRUCTURE)
}
