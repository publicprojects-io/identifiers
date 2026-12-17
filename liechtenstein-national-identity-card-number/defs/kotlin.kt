// ==== liechtenstein-national-identity-card-number
private fun validateCompact(s: String): ErrorKind? {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (lettersThenDigits(s, 2, 8) == null) {
        return null
    }
    return lettersThenDigits(s, 2, 9)
}
/**
 * Checks that [s] is exactly [letters] upper-case letters followed by [digits] digits: a
 * non-alphanumeric or lower-case character is CHARACTERS, the wrong total length is LENGTH, and
 * letters and digits in the wrong places are STRUCTURE.
 */
private fun lettersThenDigits(s: String, letters: Int, digits: Int): ErrorKind? {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // The total length is fixed by the layout.
    if (s.length != letters + digits) {
        return ErrorKind.LENGTH
    }
    // The prefix must be all letters and the rest all digits.
    return if (isUpper(s.substring(0, letters)) && isDigits(s.substring(letters))) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("ID0221435860", ErrorKind.LENGTH)
    expect("0D022143586", ErrorKind.STRUCTURE)
}
