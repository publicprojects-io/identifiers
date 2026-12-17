// ==== malaysia-kad-pengenalan
static E validate_compact(const char *s, size_t n) {
    // A MyKad number is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return is_month_day(field(s + 2, 2), field(s + 4, 2)) ? E_OK : E_DATE;
}
// TESTS
static void test_checks_month_day_and_leap_day(void) {
    expect("800101-14-5678", E_OK);
    expect("990229-14-5678", E_OK);
    expect("800230-14-5678", E_DATE);
}
