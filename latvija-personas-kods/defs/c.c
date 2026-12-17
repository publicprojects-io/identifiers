// ==== latvija-personas-kods
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (starts_with(s, n, "32")) {
        return E_OK;
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    uint32_t d[11];
    digits_of(s, n, d);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (d[6] > 2) {
        return E_STRUCTURE;
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    uint32_t century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s + 4, 2), field(s + 2, 2), field(s, 2))) {
        return E_DATE;
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    int64_t sum = (int64_t)weighted_sum(d, 11, (const uint32_t[]){1, 6, 3, 7, 9, 10, 5, 8, 4, 2}, 10);
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    int64_t check = (((1101 - sum) % 11) + 11) % 11 % 10;
    // The eleventh digit must match; otherwise Checksum.
    return check == (int64_t)d[10] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_modern_prefix_and_legacy_century(void) {
    expect("32009999999", E_OK);
    expect("290200-20017", E_OK);
    expect("290200-00017", E_DATE);
    expect("161175-39997", E_STRUCTURE);
    expect("161175-19998", E_CHECKSUM);
}
