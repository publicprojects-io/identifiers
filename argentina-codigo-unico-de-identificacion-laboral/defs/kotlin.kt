// ==== argentina-codigo-unico-de-identificacion-laboral
private fun validateCompact(s: String): ErrorKind? {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    checkDigits(s, 11)?.let { return it }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (s.substring(0, 2) !in listOf("20", "23", "24", "27", "30", "33", "34")) {
        return ErrorKind.STRUCTURE
    }
    val d = digitsOf(s)
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    val n = 11 - weightedSum(d, intArrayOf(5, 4, 3, 2, 7, 6, 5, 4, 3, 2)) % 11
    val check = if (n == 11) 0 else n
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return if (check != 10 && check == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("2012345678", ErrorKind.LENGTH)
    expect("00123456786", ErrorKind.STRUCTURE)
    expect("30123456786", ErrorKind.CHECKSUM)
}
