// ==== qazaqstan-zheke-saikestendiru-nomiri
static E validate_compact(const char *s, size_t n) {
    // An IIN is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[12];
    digits_of(s, n, d);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6) {
        return E_STRUCTURE;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    uint32_t century = 1800 + (d[6] - 1) / 2 * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!is_calendar_date(century + field(s, 2), field(s + 2, 2), field(s + 4, 2))) {
        return E_DATE;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    uint32_t check = weighted_sum(d, 12, (const uint32_t[]){1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}, 11) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10) {
        check = weighted_sum(d, 12, (const uint32_t[]){3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2}, 11) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check != 10 && check == d[11] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("050101300016", E_CHECKSUM);
}
