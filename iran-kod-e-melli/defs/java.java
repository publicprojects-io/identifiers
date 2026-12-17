// ==== iran-kod-e-melli
private static ErrorKind validateCompact(String s) {
    // A national code is ten digits (the first three identify the issuing office).
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if (s.chars().allMatch(c -> c == s.charAt(0))) {
        return ErrorKind.STRUCTURE;
    }
    int[] d = digitsOf(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    int remainder = weightedSum(d, new int[] {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    int check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksRepeatedDigitsAndLowRemainders() {
    expect("0499370899", null);
    expect("0499370090", null);
    expect("0499370041", null);
    expect("1111111111", ErrorKind.STRUCTURE);
    expect("0499370890", ErrorKind.CHECKSUM);
}
