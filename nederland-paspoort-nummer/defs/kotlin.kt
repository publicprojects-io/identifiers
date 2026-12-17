// ==== nederland-paspoort-nummer
private fun validateCompact(s: String): ErrorKind? {
    // Dutch passports and identity cards share one document-number layout.
    return dutchDocumentNumber(s)
}
/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
 * CHARACTERS or LENGTH), two letters first, a digit last, and no letter O anywhere (else
 * STRUCTURE). No check digit is published, so none is applied.
 */
private fun dutchDocumentNumber(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // The document number is always nine characters.
    if (s.length != 9) {
        return ErrorKind.LENGTH
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    val shape = isUpper(s.substring(0, 2)) && s[8] in '0'..'9' && s.indexOf('O') < 0
    // Any deviation from that layout is a Structure error.
    return if (shape) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun rejectsTheLetterO() {
    // The letter O is never used in a document number.
    expect("SPOCI2014", ErrorKind.STRUCTURE)
    // The second character must be a letter, not a digit.
    expect("S1ECI2014", ErrorKind.STRUCTURE)
    // The last character must be a digit.
    expect("SPECI201X", ErrorKind.STRUCTURE)
}

@Test
fun coversWorkedCases() {
    expect("SPECI201", ErrorKind.LENGTH)
}
