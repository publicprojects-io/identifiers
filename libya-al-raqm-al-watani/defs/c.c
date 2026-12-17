// ==== libya-al-raqm-al-watani
static E validate_compact(const char *s, size_t n) {
    // A national number is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return E_STRUCTURE;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    uint32_t year = field(s + 1, 4);
    if (year >= 1900 && year <= 2099) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("11980001234", E_LENGTH);
    expect("319800012345", E_STRUCTURE);
    expect("118800012345", E_STRUCTURE);
    expect("220050012345", E_OK);
}
