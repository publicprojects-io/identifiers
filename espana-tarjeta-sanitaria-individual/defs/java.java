// ==== espana-tarjeta-sanitaria-individual
private static ErrorKind validateCompact(String s) {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return s.length() >= 8 && s.length() <= 16 ? null : ErrorKind.LENGTH;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("00000000000000000000", ErrorKind.LENGTH);
}
