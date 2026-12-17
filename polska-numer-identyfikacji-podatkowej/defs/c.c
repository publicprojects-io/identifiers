// ==== polska-numer-identyfikacji-podatkowej
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly ten (else Length).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    uint32_t d[10];
    digits_of(s, n, d);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){6, 5, 7, 2, 3, 4, 5, 6, 7}, 9) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return remainder != 10 && remainder == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0234563218", E_CHECKSUM);
}
