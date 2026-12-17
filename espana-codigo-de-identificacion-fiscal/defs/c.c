// ==== espana-codigo-de-identificacion-fiscal
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (n != 9) {
        return E_LENGTH;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!is_digits(s, 8) || !is_upper_letter(s[8])) {
        return E_STRUCTURE;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    static const char table[] = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    size_t index = (size_t)(number(s, 8) % 23);
    // Position 9 must be that letter; otherwise Checksum.
    return table[index] == s[8] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("99111222J", E_OK);
    expect("99111222M", E_CHECKSUM);
}
