// ==== turkiye-tc-kimlik-numarasi
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Numbers are never issued with a leading zero (STRUCTURE).
    if (s.startsWith("0")) {
        return ErrorKind.STRUCTURE
    }
    // Signed digit values, because the first check subtracts and can go negative (Kotlin Ints
    // are signed already).
    val d = digitsOf(s)
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    val odd = d[0] + d[2] + d[4] + d[6] + d[8]
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    val even = d[1] + d[3] + d[5] + d[7]
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // The floor modulo keeps the result in 0..10 even when the difference is negative.
    if (Math.floorMod(odd * 7 - even, 10) != d[9]) {
        return ErrorKind.CHECKSUM
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    var sum = 0
    for (i in 0 until 10) {
        sum += d[i]
    }
    return if (sum % 10 == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("00000000146", ErrorKind.STRUCTURE)
    expect("20000000146", ErrorKind.CHECKSUM)
}
