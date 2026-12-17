// ==== nederland-burgerservice-nummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    checkDigits(s, 9)?.let { return it }
    // Digit values (Kotlin Ints are signed, as the last digit has a negative weight).
    val d = digitsOf(s)
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    val sum = weightedSum(d, intArrayOf(9, 8, 7, 6, 5, 4, 3, 2, -1))
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is CHECKSUM.
    return if (sum % 11 == 0 && sum != 0) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksElfproefAndRejectsAllZeros() {
    expect("111222333", null)
    expect("000000000", ErrorKind.CHECKSUM)
    expect("111222334", ErrorKind.CHECKSUM)
}
