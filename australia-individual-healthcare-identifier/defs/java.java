// ==== australia-individual-healthcare-identifier
private static ErrorKind validateCompact(String s) {
    // An IHI is sixteen digits, in the same format as a card number.
    ErrorKind shape = checkDigits(s, 16);
    if (shape != null) {
        return shape;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.startsWith("800360")) {
        return ErrorKind.STRUCTURE;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("800360876543210", ErrorKind.LENGTH);
    expect("0003608765432109", ErrorKind.STRUCTURE);
    expect("8003600765432109", ErrorKind.CHECKSUM);
}
