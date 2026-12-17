// ==== iran-kod-e-melli
static E validate_compact(const char *s, size_t n) {
    // A national code is ten digits (the first three identify the issuing office).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    bool same = true;
    for (size_t i = 1; i < n; i++) {
        if (s[i] != s[0]) {
            same = false;
            break;
        }
    }
    if (same) {
        return E_STRUCTURE;
    }
    uint32_t d[10];
    digits_of(s, n, d);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){10, 9, 8, 7, 6, 5, 4, 3, 2}, 9) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    uint32_t check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_repeated_digits_and_low_remainders(void) {
    expect("0499370899", E_OK);
    expect("0499370090", E_OK);
    expect("0499370041", E_OK);
    expect("1111111111", E_STRUCTURE);
    expect("0499370890", E_CHECKSUM);
}
