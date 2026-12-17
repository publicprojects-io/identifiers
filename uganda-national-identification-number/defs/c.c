// ==== uganda-national-identification-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // A NIN is exactly fourteen characters.
    if (n != 14) {
        return E_LENGTH;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if (is_upper(s, 2) && is_digits(s + 2, 8)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("CM90123456ABC", E_LENGTH);
    expect("C190123456ABCD", E_STRUCTURE);
    expect("CM9012345AABCD", E_STRUCTURE);
    expect("CF85012345678X", E_OK);
}
