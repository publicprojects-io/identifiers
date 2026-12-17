// ==== luxembourg-matricule
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else DATE).
    if (!isCalendarDate(field(s.substring(0, 4)), field(s.substring(4, 6)), field(s.substring(6, 8)))) {
        return ErrorKind.DATE;
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    boolean luhn = luhnValid(s.substring(0, 12));
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    boolean verhoeff = verhoeffValid(s.substring(0, 11) + s.substring(12));
    // Both check digits must hold; either failing is CHECKSUM.
    return luhn && verhoeff ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void rejectsEachCheckDigit() {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", ErrorKind.CHECKSUM);
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", ErrorKind.CHECKSUM);
    // Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", ErrorKind.DATE);
}

@Test
void coversWorkedCases() {
    expect("189312010573", ErrorKind.LENGTH);
}
