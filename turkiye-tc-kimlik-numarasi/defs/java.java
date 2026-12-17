// ==== turkiye-tc-kimlik-numarasi
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // Numbers are never issued with a leading zero (STRUCTURE).
    if (s.startsWith("0")) {
        return ErrorKind.STRUCTURE;
    }
    // Signed digit values, because the first check subtracts and can go negative (Java ints
    // are signed already).
    int[] d = digitsOf(s);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    int odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    int even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // The floor modulo keeps the result in 0..10 even when the difference is negative.
    if (Math.floorMod(odd * 7 - even, 10) != d[9]) {
        return ErrorKind.CHECKSUM;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    int sum = 0;
    for (int i = 0; i < 10; i++) {
        sum += d[i];
    }
    return sum % 10 == d[10] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("00000000146", ErrorKind.STRUCTURE);
    expect("20000000146", ErrorKind.CHECKSUM);
}
