// ==== united-kingdom-national-health-service-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits are allowed (else CHARACTERS), and exactly ten of them (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    val d = digitsOf(s)
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    val remainder = weightedSum(d, intArrayOf(10, 9, 8, 7, 6, 5, 4, 3, 2)) % 11
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    val check = if (remainder == 0) 0 else 11 - remainder
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report CHECKSUM.
    if (check == 10 || check != d[9]) {
        return ErrorKind.CHECKSUM
    }
    // All rules passed.
    return null
}
// TESTS
@Test
fun checksModulus11AndUnissuedTen() {
    expect("9434765080", null)
    expect("9434765030", ErrorKind.CHECKSUM)
    expect("9434765918", ErrorKind.CHECKSUM)
}
