// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
static E validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // One letter and nine digits: ten characters.
    if (n != 10) {
        return E_LENGTH;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!is_upper_letter(s[0]) || !(s[1] == '1' || s[1] == '2' || s[1] == '8' || s[1] == '9')
        || !is_digits(s + 1, n - 1)) {
        return E_STRUCTURE;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const char *letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    uint32_t position = 0;
    for (uint32_t i = 0; letters[i] != '\0'; i++) {
        if (letters[i] == s[0]) {
            position = i;
            break;
        }
    }
    uint32_t code = position + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    uint32_t d[9];
    digits_of(s + 1, n - 1, d);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    uint32_t sum = code / 10 + code % 10 * 9 + weighted_sum(d, 9, (const uint32_t[]){8, 7, 6, 5, 4, 3, 2, 1}, 8) + d[8];
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 == 0 ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0123456789", E_STRUCTURE);
    expect("B123456789", E_CHECKSUM);
}
