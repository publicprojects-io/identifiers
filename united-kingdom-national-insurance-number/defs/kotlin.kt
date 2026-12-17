// ==== united-kingdom-national-insurance-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else LENGTH).
    if (s.length != 9) {
        return ErrorKind.LENGTH
    }
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    val shape = firstOk(s[0]) &&
        firstOk(s[1]) &&
        s[1] != 'O' &&
        isDigits(s.substring(2, 8)) &&
        s[8] in 'A'..'D'
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is STRUCTURE.
    if (!shape || s.substring(0, 2) in listOf("BG", "GB", "KN", "NK", "NT", "TN", "ZZ")) {
        return ErrorKind.STRUCTURE
    }
    // There is no check digit, so the shape is all that can be verified.
    return null
}
/**
 * A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are never
 * used because they are easily misread.
 */
private fun firstOk(c: Char): Boolean = c in 'A'..'Z' && "DFIQUV".indexOf(c) < 0
// TESTS
@Test
fun coversProseExample() {
    expect("AB123456A", null)
}
