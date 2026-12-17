// ==== senegal-carte-d-identite-biometrique-cedeao
static E validate_compact(const char *s, size_t n) {
    // A card number is seventeen digits.
    E r = check_digits(s, n, (const size_t[]){17}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return E_STRUCTURE;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if (is_calendar_date(field(s + 3, 4), field(s + 7, 2), field(s + 9, 2))) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1011980011512345", E_LENGTH);
    expect("30119800115123456", E_STRUCTURE);
    expect("10119800230123456", E_DATE);
    expect("21420000229000011", E_OK);
}
