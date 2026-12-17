// ==== slovenija-emso
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    uint32_t d[13];
    digits_of(s, n, d);
    // Positions 5-7 are the last three digits of the year of birth.
    uint32_t yyy = field(s + 4, 3);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    uint32_t year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(year, field(s + 2, 2), field(s, 2))) {
        return E_DATE;
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    uint32_t check = 11 - weighted_sum(d, 13, (const uint32_t[]){7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2}, 12) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return check != 10 && check == d[12] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_millennium_year_and_unissued_ten(void) {
    expect("2902000500004", E_OK);
    expect("0101006500030", E_OK);
    expect("0101006500090", E_CHECKSUM);
    expect("2902900500004", E_DATE);
}
