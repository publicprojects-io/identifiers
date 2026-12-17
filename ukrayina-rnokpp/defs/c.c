// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
static E validate_compact(const char *s, size_t n) {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Signed integers, because the first weight is negative.
    static const int64_t weights[9] = {-1, 5, 7, 9, 4, 6, 10, 5, 7};
    int64_t d[10];
    for (size_t i = 0; i < 10; i++) {
        d[i] = (int64_t)(s[i] - '0');
    }
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (zip stops after nine weights).
    int64_t sum = 0;
    for (size_t i = 0; i < 9; i++) {
        sum += d[i] * weights[i];
    }
    // rem_euclid keeps the remainder in 0 to 10 even for a negative sum; then modulo 10 turns
    // 10 into 0. The result must equal the tenth digit, else Checksum.
    return ((sum % 11) + 11) % 11 % 10 == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("300632185", E_LENGTH);
    expect("0006321856", E_CHECKSUM);
}
