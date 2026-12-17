// ==== singapore-national-registration-identity-card
private static ErrorKind validateCompact(String s) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.length() != 9) {
        return ErrorKind.LENGTH;
    }
    char first = s.charAt(0);
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    boolean prefix = first == 'S' || first == 'T' || first == 'F' || first == 'G';
    if (!prefix || !isDigits(s.substring(1, 8)) || !isUpper(s.substring(8, 9))) {
        return ErrorKind.STRUCTURE;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    int offset = first == 'T' || first == 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    int sum = weightedSum(digitsOf(s.substring(1, 8)), new int[] {2, 7, 6, 5, 4, 3, 2}) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    String table = first == 'S' || first == 'T' ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table.charAt(sum % 11) == s.charAt(8) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("S1234567", ErrorKind.LENGTH);
    expect("01234567D", ErrorKind.STRUCTURE);
    expect("F1234567D", ErrorKind.CHECKSUM);
}
