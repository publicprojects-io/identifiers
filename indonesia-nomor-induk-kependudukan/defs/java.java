// ==== indonesia-nomor-induk-kependudukan
private static ErrorKind validateCompact(String s) {
    // A NIK is sixteen digits.
    ErrorKind shape = checkDigits(s, 16);
    if (shape != null) {
        return shape;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.startsWith("00")) {
        return ErrorKind.STRUCTURE;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    int day = field(s.substring(6, 8));
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return isMonthDay(field(s.substring(8, 10)), day) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0071014501800001", ErrorKind.STRUCTURE);
}
