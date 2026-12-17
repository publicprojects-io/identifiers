// ==== alba-community-health-index
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly ten of them (else Length).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!is_month_day(field(s + 2, 2), field(s, 2))) {
        return E_DATE;
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    uint32_t d[10];
    digits_of(s, n, d);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){10, 9, 8, 7, 6, 5, 4, 3, 2}, 9) % 11;
    // 11 minus the remainder, with 11 written as 0.
    uint32_t check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check == 10 || check != d[9]) {
        return E_CHECKSUM;
    }
    // Date and check digit are both valid.
    return E_OK;
}
// TESTS
static void test_rejects_wrong_check_and_bad_date(void) {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", E_CHECKSUM);
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", E_DATE);
    // Nine digits is one short of the required ten.
    expect("010101001", E_LENGTH);
}
