// ==== france-numero-d-identification-au-repertoire
static E validate_compact(const char *s, size_t n) {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (n == 0) {
        return E_CHARACTERS;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i]) && s[i] != 'A' && s[i] != 'B') {
            return E_CHARACTERS;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (n != 15) {
        return E_LENGTH;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const char *department = s + 5;
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!is_digits(s, 5)
        || !(is_digits(department, 2) || equals(department, 2, "2A") || equals(department, 2, "2B"))
        || !is_digits(s + 7, n - 7)) {
        return E_STRUCTURE;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    char body[13];
    memcpy(body, s, 13);
    if (body[6] == 'A') {
        body[5] = '1';
        body[6] = '9';
    } else if (body[6] == 'B') {
        body[5] = '1';
        body[6] = '8';
    }
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if ((uint64_t)(97 - modulo(body, 13, 97)) == number(s + 13, n - 13)) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("A55081416802538", E_STRUCTURE);
    expect("055081416802538", E_CHECKSUM);
}
