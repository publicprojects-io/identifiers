// ==== espana-codigo-de-identificacion-fiscal
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Eight digits plus one letter: nine characters (else LENGTH).
    if (s.length() != 9) {
        return ErrorKind.LENGTH;
    }
    // Positions 1-8 must be digits and position 9 a letter (else STRUCTURE).
    if (!isDigits(s.substring(0, 8)) || !isUpper(s.substring(8, 9))) {
        return ErrorKind.STRUCTURE;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    String table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23).
    int index = (int) (number(s.substring(0, 8)) % 23);
    // Position 9 must be that letter; otherwise CHECKSUM.
    return table.charAt(index) == s.charAt(8) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("99111222J", null);
    expect("99111222M", ErrorKind.CHECKSUM);
}
