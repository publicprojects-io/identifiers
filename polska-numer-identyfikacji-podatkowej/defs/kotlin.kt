// ==== polska-numer-identyfikacji-podatkowej
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    val d = digitsOf(s)
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    val remainder = weightedSum(d, intArrayOf(6, 5, 7, 2, 3, 4, 5, 6, 7)) % 11
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is CHECKSUM.
    return if (remainder != 10 && remainder == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0234563218", ErrorKind.CHECKSUM)
}
