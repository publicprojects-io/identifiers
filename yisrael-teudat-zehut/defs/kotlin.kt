// ==== yisrael-teudat-zehut
private fun validateCompact(s: String): ErrorKind? {
    // The full nine-digit form, including leading zeros, is required.
    checkDigits(s, 9)?.let { return it }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    val d = digitsOf(s)
    var total = 0
    for (i in d.indices) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        val product = d[i] * (if (i % 2 == 0) 1 else 2)
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += if (product > 9) product - 9 else product
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return if (total % 10 == 0) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksNineDigitsAndLuhn() {
    expect("000000018", null)
    expect("18", ErrorKind.LENGTH)
    expect("000000019", ErrorKind.CHECKSUM)
}
