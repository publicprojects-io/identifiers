// ==== portugal-numero-de-identificacao-fiscal
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    checkDigits(s, 9)?.let { return it }
    // Digit values: d[0..8] the number, d[8] the check digit.
    val d = digitsOf(s)
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    val check = 11 - weightedSum(d, intArrayOf(9, 8, 7, 6, 5, 4, 3, 2)) % 11
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise CHECKSUM.
    return if ((if (check >= 10) 0 else check) == d[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksTenAndElevenMapToZero() {
    expect("123456789", null)
    expect("200000080", null)
    expect("200000020", null)
    expect("123456780", ErrorKind.CHECKSUM)
}
