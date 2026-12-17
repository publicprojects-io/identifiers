// ==== bharat-permanent-account-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // A PAN is exactly ten characters.
    if (s.length() != 10) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s.substring(0, 5)) && isDigits(s.substring(5, 9)) && isUpper(s.substring(9)))) {
        return ErrorKind.STRUCTURE;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return "ABCFGHJLPT".indexOf(s.charAt(3)) >= 0 && field(s.substring(5, 9)) != 0 ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("ABCPE1234", ErrorKind.LENGTH);
    expect("ABCPE12345", ErrorKind.STRUCTURE);
    expect("ABCXE1234F", ErrorKind.STRUCTURE);
    expect("ABCPE0000F", ErrorKind.STRUCTURE);
    expect("ABCCE1234F", null);
}
