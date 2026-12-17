// ==== hanguk-jumin-deungnok-beonho
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters), thirteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    uint32_t century;
    char c = s[6];
    if (c == '9' || c == '0') {
        century = 1800;
    } else if (c == '1' || c == '2' || c == '5' || c == '6') {
        century = 1900;
    } else {
        century = 2000;
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (is_calendar_date(century + field(s, 2), field(s + 2, 2), field(s + 4, 2))) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_uses_the_century_digit(void) {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", E_OK);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", E_DATE);
}

static void test_covers_worked_cases(void) {
    expect("800101123456", E_LENGTH);
}
