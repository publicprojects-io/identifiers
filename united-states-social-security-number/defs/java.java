// ==== united-states-social-security-number
private static ErrorKind validateCompact(String s) {
    // An SSN is nine digits.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // Digits 1-3 are the area number.
    int area = field(s.substring(0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || s.substring(3, 5).equals("00") || s.substring(5).equals("0000")) {
        return ErrorKind.STRUCTURE;
    }
    return null;
}
// TESTS
@Test
void checksExcludedAreaGroupAndSerial() {
    expect("123-45-6789", null);
    expect("000-45-6789", ErrorKind.STRUCTURE);
    expect("666-45-6789", ErrorKind.STRUCTURE);
    expect("900-45-6789", ErrorKind.STRUCTURE);
    expect("123-00-6789", ErrorKind.STRUCTURE);
    expect("123-45-0000", ErrorKind.STRUCTURE);
}
