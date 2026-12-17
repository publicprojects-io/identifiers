// ==== espana-codigo-de-identificacion-fiscal
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Eight digits plus one letter: nine characters (else LENGTH).
    if (s.length != 9) {
        return ErrorKind.LENGTH
    }
    // Positions 1-8 must be digits and position 9 a letter (else STRUCTURE).
    if (!isDigits(s.substring(0, 8)) || !isUpper(s.substring(8, 9))) {
        return ErrorKind.STRUCTURE
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    val table = "TRWAGMYFPDXBNJZSQVHLCKE"
    // The eight-digit number modulo 23 picks the letter (always below 23).
    val index = (number(s.substring(0, 8)) % 23).toInt()
    // Position 9 must be that letter; otherwise CHECKSUM.
    return if (table[index] == s[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("99111222J", null)
    expect("99111222M", ErrorKind.CHECKSUM)
}
