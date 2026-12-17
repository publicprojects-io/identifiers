// ==== malaysia-kad-pengenalan
private fun validateCompact(s: String): ErrorKind? {
    // A MyKad number is twelve digits.
    checkDigits(s, 12)?.let { return it }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return if (isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6)))) null else ErrorKind.DATE
}
// TESTS
@Test
fun checksMonthDayAndLeapDay() {
    expect("800101-14-5678", null)
    expect("990229-14-5678", null)
    expect("800230-14-5678", ErrorKind.DATE)
}
