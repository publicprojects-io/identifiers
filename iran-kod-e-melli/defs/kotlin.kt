// ==== iran-kod-e-melli
private fun validateCompact(s: String): ErrorKind? {
    // A national code is ten digits (the first three identify the issuing office).
    checkDigits(s, 10)?.let { return it }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if (s.all { it == s[0] }) {
        return ErrorKind.STRUCTURE
    }
    val d = digitsOf(s)
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    val remainder = weightedSum(d, intArrayOf(10, 9, 8, 7, 6, 5, 4, 3, 2)) % 11
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    val check = if (remainder < 2) remainder else 11 - remainder
    // The tenth digit must equal the computed check, else Checksum.
    return if (check == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksRepeatedDigitsAndLowRemainders() {
    expect("0499370899", null)
    expect("0499370090", null)
    expect("0499370041", null)
    expect("1111111111", ErrorKind.STRUCTURE)
    expect("0499370890", ErrorKind.CHECKSUM)
}
