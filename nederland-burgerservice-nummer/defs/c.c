// ==== nederland-burgerservice-nummer
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly nine (else Length).
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // Signed digit values, because the last digit has a negative weight.
    uint32_t d[9];
    digits_of(s, n, d);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    static const int64_t weights[9] = {9, 8, 7, 6, 5, 4, 3, 2, -1};
    int64_t sum = 0;
    for (size_t i = 0; i < 9; i++) {
        sum += (int64_t)d[i] * weights[i];
    }
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    return sum % 11 == 0 && sum != 0 ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_elfproef_and_rejects_all_zeros(void) {
    expect("111222333", E_OK);
    expect("000000000", E_CHECKSUM);
    expect("111222334", E_CHECKSUM);
}
