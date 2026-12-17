// ==== magyarorszag-taj-szam
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    checkDigits(s, 9)?.let { return it }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    val d = digitsOf(s)
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise CHECKSUM.
    return if (weightedSum(d, intArrayOf(3, 7, 3, 7, 3, 7, 3, 7)) % 10 == d[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksAlternatingThreeSevenWeights() {
    expect("111 111 110", null)
    expect("123 456 788", null)
    expect("111 111 111", ErrorKind.CHECKSUM)
}
