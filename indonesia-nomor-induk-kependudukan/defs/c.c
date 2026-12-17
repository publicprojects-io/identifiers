// ==== indonesia-nomor-induk-kependudukan
static E validate_compact(const char *s, size_t n) {
    // A NIK is sixteen digits.
    E r = check_digits(s, n, (const size_t[]){16}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (starts_with(s, n, "00")) {
        return E_STRUCTURE;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    uint32_t day = field(s + 6, 2);
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return is_month_day(field(s + 8, 2), day) ? E_OK : E_DATE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0071014501800001", E_STRUCTURE);
}
