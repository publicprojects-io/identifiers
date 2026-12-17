// ==== turkiye-tc-kimlik-numarasi
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // Numbers are never issued with a leading zero (Structure).
    if (starts_with(s, n, "0")) {
        return E_STRUCTURE;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    uint32_t u[11];
    digits_of(s, n, u);
    int64_t d[11];
    for (size_t i = 0; i < 11; i++) {
        d[i] = (int64_t)u[i];
    }
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    int64_t odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    int64_t even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if ((((odd * 7 - even) % 10) + 10) % 10 != d[9]) {
        return E_CHECKSUM;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    int64_t total = 0;
    for (size_t i = 0; i < 10; i++) {
        total += d[i];
    }
    return total % 10 == d[10] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("00000000146", E_STRUCTURE);
    expect("20000000146", E_CHECKSUM);
}
