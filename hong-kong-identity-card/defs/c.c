// ==== hong-kong-identity-card
// Letter values: A is 10 through Z at 35.
static uint32_t letter(char c) {
    return (uint32_t)(c - 'A') + 10;
}
static E validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The number of leading letters: one for most cards, two for some later series.
    size_t letters = 0;
    while (letters < n && is_upper_letter(s[letters])) {
        letters++;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    bool shape = letters >= 1 && letters <= 2
        && n == letters + 7
        && is_digits(s + letters, 6)
        && (is_digit(s[n - 1]) || s[n - 1] == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        return n >= 8 && n <= 9 ? E_STRUCTURE : E_LENGTH;
    }
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    uint32_t values[8];
    values[0] = letters == 1 ? 36 : letter(s[0]);
    values[1] = letter(s[letters - 1]);
    // Then the six digits, giving eight values in all.
    digits_of(s + letters, 6, values + 2);
    // The eight values are weighted 9 down to 2 from the left.
    uint32_t sum = weighted_sum(values, 8, (const uint32_t[]){9, 8, 7, 6, 5, 4, 3, 2}, 8);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    uint32_t value = 11 - sum % 11;
    char expected;
    if (value == 11) {
        expected = '0';
    } else if (value == 10) {
        expected = 'A';
    } else {
        expected = (char)('0' + value);
    }
    // The computed character must equal the last character, else Checksum.
    return expected == s[n - 1] ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/' && c != '(' && c != ')') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}
// TESTS
static void test_checks_one_and_two_letter_prefixes(void) {
    expect("A123456(3)", E_OK);
    expect("AB123402(A)", E_OK);
    expect("A123404(0)", E_OK);
    expect("ABC12345(6)", E_STRUCTURE);
    expect("A123456(B)", E_STRUCTURE);
    expect("A123456(4)", E_CHECKSUM);
}
