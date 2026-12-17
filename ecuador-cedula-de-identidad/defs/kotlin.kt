// ==== ecuador-cedula-de-identidad
private fun validateCompact(s: String): ErrorKind? {
    // A cédula is exactly ten digits.
    checkDigits(s, 10)?.let { return it }
    val d = digitsOf(s)
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    val province = field(s.substring(0, 2))
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!(province in 1..24 || province == 30) || d[2] > 5) {
        return ErrorKind.STRUCTURE
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    var sum = 0
    for (i in 0 until 9) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        val product = d[i] * (if (i % 2 == 0) 2 else 1)
        // Reduce a product of 10 to 18 to its digit sum.
        sum += if (product > 9) product - 9 else product
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return if ((10 - sum % 10) % 10 == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksProvinceAbroadAndPersonDigit() {
    expect("1710034065", null)
    expect("3010034068", null)
    expect("2510034065", ErrorKind.STRUCTURE)
    expect("1760034065", ErrorKind.STRUCTURE)
    expect("1710034066", ErrorKind.CHECKSUM)
}
