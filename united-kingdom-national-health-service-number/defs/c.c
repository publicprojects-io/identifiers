// ==== united-kingdom-national-health-service-number
static E validate_compact(const char *s, size_t n) {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    uint32_t d[10];
    digits_of(s, n, d);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){10, 9, 8, 7, 6, 5, 4, 3, 2}, 9) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    uint32_t check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if (check == 10 || check != d[9]) {
        return E_CHECKSUM;
    }
    // All rules passed.
    return E_OK;
}
// TESTS
static void test_checks_modulus11_and_unissued_ten(void) {
    expect("9434765080", E_OK);
    expect("9434765030", E_CHECKSUM);
    expect("9434765918", E_CHECKSUM);
}
