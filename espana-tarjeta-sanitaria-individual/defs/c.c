// ==== espana-tarjeta-sanitaria-individual
static E validate_compact(const char *s, size_t n) {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (n >= 8 && n <= 16) {
        return E_OK;
    }
    return E_LENGTH;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("00000000000000000000", E_LENGTH);
}
