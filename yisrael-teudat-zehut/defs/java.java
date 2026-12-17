// ==== yisrael-teudat-zehut
private static ErrorKind validateCompact(String s) {
    // The full nine-digit form, including leading zeros, is required.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    int[] d = digitsOf(s);
    int total = 0;
    for (int i = 0; i < d.length; i++) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        int product = d[i] * (i % 2 == 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksNineDigitsAndLuhn() {
    expect("000000018", null);
    expect("18", ErrorKind.LENGTH);
    expect("000000019", ErrorKind.CHECKSUM);
}
