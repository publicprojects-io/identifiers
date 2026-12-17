// ==== qatar-al-raqm-al-shakhsi
static E validate_compact(const char *s, size_t n) {
    // A QID is eleven digits.
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if (s[0] == '2' || s[0] == '3') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("2856341234", E_LENGTH);
    expect("18563412345", E_STRUCTURE);
}
