// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private static ErrorKind validateCompact(String s) {
    // A VOEN is ten digits.
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    char type = s.charAt(9);
    return type == '1' || type == '2' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("140005742", ErrorKind.LENGTH);
    expect("1400057423", ErrorKind.STRUCTURE);
    expect("1525855852", null);
}
