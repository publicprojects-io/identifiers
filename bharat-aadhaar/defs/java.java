// ==== bharat-aadhaar
private static ErrorKind validateCompact(String s) {
    // An Aadhaar number is always twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s.startsWith("0") || s.startsWith("1")) {
        return ErrorKind.STRUCTURE;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeffValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void rejectsALeadingOneAndAWrongCheck() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", ErrorKind.STRUCTURE);
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", ErrorKind.CHECKSUM);
}
