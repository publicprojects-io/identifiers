// ==== bharat-permanent-account-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // A PAN is exactly ten characters.
    if (n != 10) {
        return E_LENGTH;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(is_upper(s, 5) && is_digits(s + 5, 4) && is_upper(s + 9, 1))) {
        return E_STRUCTURE;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if (byte_in(s[3], "ABCFGHJLPT") && field(s + 5, 4) != 0) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("ABCPE1234", E_LENGTH);
    expect("ABCPE12345", E_STRUCTURE);
    expect("ABCXE1234F", E_STRUCTURE);
    expect("ABCPE0000F", E_STRUCTURE);
    expect("ABCCE1234F", E_OK);
}
