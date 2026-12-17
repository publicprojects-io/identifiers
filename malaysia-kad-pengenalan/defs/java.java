// ==== malaysia-kad-pengenalan
private static ErrorKind validateCompact(String s) {
    // A MyKad number is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6))) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void checksMonthDayAndLeapDay() {
    expect("800101-14-5678", null);
    expect("990229-14-5678", null);
    expect("800230-14-5678", ErrorKind.DATE);
}
