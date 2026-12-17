// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private fun validateCompact(s: String): ErrorKind? {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    checkDigits(s, 10)?.let { return it }
    // Kotlin Ints are signed, so the negative first weight needs no special type.
    val d = digitsOf(s)
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    val sum = weightedSum(d, intArrayOf(-1, 5, 7, 9, 4, 6, 10, 5, 7))
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return if (sum.mod(11) % 10 == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("300632185", ErrorKind.LENGTH)
    expect("0006321856", ErrorKind.CHECKSUM)
}
