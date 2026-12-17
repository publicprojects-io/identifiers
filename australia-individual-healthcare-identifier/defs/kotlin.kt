// ==== australia-individual-healthcare-identifier
private fun validateCompact(s: String): ErrorKind? {
    // An IHI is sixteen digits, in the same format as a card number.
    checkDigits(s, 16)?.let { return it }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.startsWith("800360")) {
        return ErrorKind.STRUCTURE
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("800360876543210", ErrorKind.LENGTH)
    expect("0003608765432109", ErrorKind.STRUCTURE)
    expect("8003600765432109", ErrorKind.CHECKSUM)
}
