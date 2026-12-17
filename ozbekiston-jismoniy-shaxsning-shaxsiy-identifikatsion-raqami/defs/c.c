// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters), fourteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){14}, 1);
    if (r != E_OK) {
        return r;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (s[0] >= '1' && s[0] <= '6') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("3123456789012", E_LENGTH);
    expect("01234567890123", E_STRUCTURE);
}
