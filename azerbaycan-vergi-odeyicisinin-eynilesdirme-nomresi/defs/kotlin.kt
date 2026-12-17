// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private fun validateCompact(s: String): ErrorKind? {
    // A VOEN is ten digits.
    checkDigits(s, 10)?.let { return it }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return if (s[9] == '1' || s[9] == '2') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("140005742", ErrorKind.LENGTH)
    expect("1400057423", ErrorKind.STRUCTURE)
    expect("1525855852", null)
}
