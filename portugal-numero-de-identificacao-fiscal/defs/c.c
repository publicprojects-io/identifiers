// ==== portugal-numero-de-identificacao-fiscal
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly nine (else Length).
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    uint32_t d[9];
    digits_of(s, n, d);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    uint32_t check = 11 - weighted_sum(d, 9, (const uint32_t[]){9, 8, 7, 6, 5, 4, 3, 2}, 8) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) == d[8] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_ten_and_eleven_map_to_zero(void) {
    expect("123456789", E_OK);
    expect("200000080", E_OK);
    expect("200000020", E_OK);
    expect("123456780", E_CHECKSUM);
}
