// ==== uganda-national-identification-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // A NIN is exactly fourteen characters.
    if (s.length() != 14) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return isUpper(s.substring(0, 2)) && isDigits(s.substring(2, 10)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("CM90123456ABC", ErrorKind.LENGTH);
    expect("C190123456ABCD", ErrorKind.STRUCTURE);
    expect("CM9012345AABCD", ErrorKind.STRUCTURE);
    expect("CF85012345678X", null);
}
