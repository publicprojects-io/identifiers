// ==== hong-kong-identity-card
private static ErrorKind validateCompact(String s) {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The number of leading letters: one for most cards, two for some later series.
    int letters = 0;
    while (letters < s.length() && s.charAt(letters) >= 'A' && s.charAt(letters) <= 'Z') {
        letters++;
    }
    char last = s.charAt(s.length() - 1);
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    boolean shape = letters >= 1
        && letters <= 2
        && s.length() == letters + 7
        && isDigits(s.substring(letters, letters + 6))
        && ((last >= '0' && last <= '9') || last == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        return s.length() >= 8 && s.length() <= 9 ? ErrorKind.STRUCTURE : ErrorKind.LENGTH;
    }
    // Letter values: A is 10 through Z at 35.
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. The character at index
    // letters - 1 is the last letter.
    int[] values = new int[8];
    values[0] = letters == 1 ? 36 : s.charAt(0) - 'A' + 10;
    values[1] = s.charAt(letters - 1) - 'A' + 10;
    // Then the six digits, giving eight values in all.
    System.arraycopy(digitsOf(s.substring(letters, letters + 6)), 0, values, 2, 6);
    // The eight values are weighted 9 down to 2 from the left.
    int sum = weightedSum(values, new int[] {9, 8, 7, 6, 5, 4, 3, 2});
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    int n = 11 - sum % 11;
    char expected = n == 11 ? '0' : n == 10 ? 'A' : (char) ('0' + n);
    // The computed character must equal the last character, else Checksum.
    return expected == last ? null : ErrorKind.CHECKSUM;
}
private static String compactUnchecked(String value) {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return stripSeparators(value).replace("(", "").replace(")", "");
}
// TESTS
@Test
void checksOneAndTwoLetterPrefixes() {
    expect("A123456(3)", null);
    expect("AB123402(A)", null);
    expect("A123404(0)", null);
    expect("ABC12345(6)", ErrorKind.STRUCTURE);
    expect("A123456(B)", ErrorKind.STRUCTURE);
    expect("A123456(4)", ErrorKind.CHECKSUM);
}
