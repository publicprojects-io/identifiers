// ==== united-kingdom-national-insurance-number
// A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
// never used because they are easily misread.
static bool first_ok(char c) {
    return is_upper_letter(c) && !byte_in(c, "DFIQUV");
}
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (n != 9) {
        return E_LENGTH;
    }
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    bool shape = first_ok(s[0])
        && first_ok(s[1])
        && s[1] != 'O'
        && is_digits(s + 2, 6)
        && s[8] >= 'A' && s[8] <= 'D';
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || equals(s, 2, "BG") || equals(s, 2, "GB") || equals(s, 2, "KN")
        || equals(s, 2, "NK") || equals(s, 2, "NT") || equals(s, 2, "TN") || equals(s, 2, "ZZ")) {
        return E_STRUCTURE;
    }
    // There is no check digit, so the shape is all that can be verified.
    return E_OK;
}
// TESTS
static void test_covers_prose_example(void) {
    expect("AB123456A", E_OK);
}
