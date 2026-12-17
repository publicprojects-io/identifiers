// ==== lietuva-asmens-kodas
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    uint32_t d[11];
    digits_of(s, n, d);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (!(d[0] >= 1 && d[0] <= 6)) {
        return E_STRUCTURE;
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    uint32_t century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s + 1, 2), field(s + 3, 2), field(s + 5, 2))) {
        return E_DATE;
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    uint32_t check = weighted_sum(d, 11, (const uint32_t[]){1, 2, 3, 4, 5, 6, 7, 8, 9, 1}, 10) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10) {
        check = weighted_sum(d, 11, (const uint32_t[]){3, 4, 5, 6, 7, 8, 9, 1, 2, 3}, 10) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check == 10) {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    return check == d[10] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("03309240064", E_STRUCTURE);
    expect("33319240064", E_DATE);
    expect("13309240064", E_CHECKSUM);
}
