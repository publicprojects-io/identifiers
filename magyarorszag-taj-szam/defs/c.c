// ==== magyarorszag-taj-szam
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly nine (else Length).
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    uint32_t d[9];
    digits_of(s, n, d);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if (weighted_sum(d, 9, (const uint32_t[]){3, 7, 3, 7, 3, 7, 3, 7}, 8) % 10 == d[8]) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_checks_alternating_three_seven_weights(void) {
    expect("111 111 110", E_OK);
    expect("123 456 788", E_OK);
    expect("111 111 111", E_CHECKSUM);
}
