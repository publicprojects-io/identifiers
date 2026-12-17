// ==== pakistan-computerized-national-identity-card
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters), thirteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (s[0] >= '1' && s[0] <= '7') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("352021234567", E_LENGTH);
    expect("0520212345671", E_STRUCTURE);
}
