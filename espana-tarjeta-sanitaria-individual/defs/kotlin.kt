// ==== espana-tarjeta-sanitaria-individual
private fun validateCompact(s: String): ErrorKind? {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return if (s.length in 8..16) null else ErrorKind.LENGTH
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("00000000000000000000", ErrorKind.LENGTH)
}
