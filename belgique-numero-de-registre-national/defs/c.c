// ==== belgique-numero-de-registre-national
// The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
static uint64_t expected(uint64_t value) {
    return 97 - (value % 97);
}
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    uint32_t month = field(s + 2, 2);
    uint32_t day = field(s + 4, 2);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 && !(month >= 20 && month <= 32) && !(month >= 40 && month <= 52)) {
        return E_DATE;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) {
        return E_DATE;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (field(s + 6, 3) == 0) {
        return E_STRUCTURE;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    uint64_t check = number(s + 9, n - 9);
    uint64_t base = number(s, 9);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check == expected(base) || check == expected(2000000000u + base)) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("20.01.01-001.37", E_OK);
}

static void test_checks_century_bis_months_and_serial(void) {
    expect("00.01.01-001.05", E_OK);
    expect("85.27.30-033.71", E_OK);
    expect("85.47.30-033.17", E_OK);
    expect("85.00.00-001.38", E_OK);
    expect("85.13.01-001.00", E_DATE);
    expect("85.07.30-000.61", E_STRUCTURE);
    expect("85.07.30-033.29", E_CHECKSUM);
}
