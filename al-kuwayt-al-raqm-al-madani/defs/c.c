// ==== al-kuwayt-al-raqm-al-madani
static E validate_compact(const char *s, size_t n) {
    // A Civil ID number is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[12];
    digits_of(s, n, d);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (!(d[0] >= 2 && d[0] <= 3)) {
        return E_STRUCTURE;
    }
    // Map 2 to 1900 and 3 to 2000.
    uint32_t century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!is_calendar_date(century + field(s + 1, 2), field(s + 3, 2), field(s + 5, 2))) {
        return E_DATE;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    uint32_t check = 11 - weighted_sum(d, 12, (const uint32_t[]){2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}, 11) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if (check < 10 && check == d[11]) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("29001150123", E_LENGTH);
    expect("190011501239", E_STRUCTURE);
    expect("290013501239", E_DATE);
    expect("290011501238", E_CHECKSUM);
    expect("290011501247", E_OK);
    expect("000000000027", E_STRUCTURE);
}
