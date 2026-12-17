// ==== liechtenstein-national-identity-card-number
private static ErrorKind validateCompact(String s) {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (lettersThenDigits(s, 2, 8) == null) {
        return null;
    }
    return lettersThenDigits(s, 2, 9);
}
/**
 * Checks that {@code s} is exactly {@code letters} upper-case letters followed by {@code digits}
 * digits: a non-alphanumeric or lower-case character is {@code CHARACTERS}, the wrong total
 * length is {@code LENGTH}, and letters and digits in the wrong places are {@code STRUCTURE}.
 */
private static ErrorKind lettersThenDigits(String s, int letters, int digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (s.length() != letters + digits) {
        return ErrorKind.LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.substring(0, letters)) && isDigits(s.substring(letters)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("ID0221435860", ErrorKind.LENGTH);
    expect("0D022143586", ErrorKind.STRUCTURE);
}
