// ==== peru-documento-nacional-de-identidad
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (s.length() != 8 && s.length() != 9) {
        return ErrorKind.LENGTH;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!isDigits(s.substring(0, 8))) {
        return ErrorKind.CHARACTERS;
    }
    // Without the optional check character there is nothing more to verify.
    if (s.length() == 8) {
        return null;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    int r = weightedSum(digitsOf(s.substring(0, 8)), new int[] {3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    char check = s.charAt(8);
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if ("65432110987".charAt(r) == check || "KJIHGFEDCBA".charAt(r) == check) {
        return null;
    }
    return ErrorKind.CHECKSUM;
}
// TESTS
@Test
void acceptsWithOrWithoutTheCheckCharacter() {
    // The bare eight-digit number has no check to fail.
    expect("10117410", null);
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", null);
    // A wrong check digit is rejected.
    expect("10117410-3", ErrorKind.CHECKSUM);
}

@Test
void coversWorkedCases() {
    expect("1011741020", ErrorKind.LENGTH);
}
