// ==== argentina-codigo-unico-de-identificacion-laboral
private static ErrorKind validateCompact(String s) {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!java.util.List.of("20", "23", "24", "27", "30", "33", "34").contains(s.substring(0, 2))) {
        return ErrorKind.STRUCTURE;
    }
    int[] d = digitsOf(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    int n = 11 - weightedSum(d, new int[] {5, 4, 3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    int check = n == 11 ? 0 : n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("2012345678", ErrorKind.LENGTH);
    expect("00123456786", ErrorKind.STRUCTURE);
    expect("30123456786", ErrorKind.CHECKSUM);
}
