// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
static E validate_compact(const char *s, size_t n) {
    // A VOEN is ten digits.
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if (s[9] == '1' || s[9] == '2') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("140005742", E_LENGTH);
    expect("1400057423", E_STRUCTURE);
    expect("1525855852", E_OK);
}
