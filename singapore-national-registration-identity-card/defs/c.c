// ==== singapore-national-registration-identity-card
static E validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (n != 9) {
        return E_LENGTH;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!(s[0] == 'S' || s[0] == 'T' || s[0] == 'F' || s[0] == 'G') || !is_digits(s + 1, 7)
        || !is_upper_letter(s[8])) {
        return E_STRUCTURE;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    uint32_t offset = (s[0] == 'T' || s[0] == 'G') ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    uint32_t d[7];
    digits_of(s + 1, 7, d);
    uint32_t sum = weighted_sum(d, 7, (const uint32_t[]){2, 7, 6, 5, 4, 3, 2}, 7) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const char *table = (s[0] == 'S' || s[0] == 'T') ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table[sum % 11] == s[8] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("S1234567", E_LENGTH);
    expect("01234567D", E_STRUCTURE);
    expect("F1234567D", E_CHECKSUM);
}
