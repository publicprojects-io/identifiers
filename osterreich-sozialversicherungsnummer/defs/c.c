// ==== osterreich-sozialversicherungsnummer
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly ten (else Length).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    uint32_t d[10];
    digits_of(s, n, d);
    // Serial numbers never start with 0 (Structure).
    if (d[0] == 0) {
        return E_STRUCTURE;
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!is_month_day(field(s + 6, 2), field(s + 4, 2))) {
        return E_DATE;
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){3, 7, 9, 0, 5, 8, 4, 2, 1, 6}, 10) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    return remainder != 10 && remainder == d[3] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0237010180", E_STRUCTURE);
}
