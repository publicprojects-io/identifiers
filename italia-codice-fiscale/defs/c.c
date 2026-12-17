// ==== italia-codice-fiscale
// Omocodia: when two people would get the same code, digits are replaced (from the right)
// by these letters, L standing for 0, M for 1, ... V for 9.
static const char OMOCODIA[] = "LMNPQRSTUV";
// Month letters: A January, B February, C March, D April, E May, H June, L July,
// M August, P September, R October, S November, T December.
static const char MONTHS[] = "ABCDEHLMPRST";
// Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
// value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
// letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
// fixed by the decree that defines the code. Even positions use the plain value.
static const uint32_t ODD[26] = {
    1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
};
// A "numeric" position holds a digit or, after omocodia, its replacement letter.
static bool numeric(char c) {
    return is_digit(c) || byte_in(c, OMOCODIA);
}
// Read a numeric position back as its digit, undoing any omocodia replacement. The
// position is always below 10, so the fallback to 0 is never used.
static uint32_t digit(char c) {
    for (uint32_t i = 0; OMOCODIA[i] != '\0'; i++) {
        if (OMOCODIA[i] == c) {
            return i;
        }
    }
    return (uint32_t)(unsigned char)((unsigned char)c - '0');
}
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Always sixteen characters (else Length).
    if (n != 16) {
        return E_LENGTH;
    }
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    bool shape = is_upper(s, 6)
        && numeric(s[6])
        && numeric(s[7])
        && is_upper_letter(s[8])
        && numeric(s[9])
        && numeric(s[10])
        && is_upper_letter(s[11])
        && numeric(s[12]) && numeric(s[13]) && numeric(s[14])
        && is_upper_letter(s[15]);
    if (!shape) {
        return E_STRUCTURE;
    }
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    uint32_t month = 0;
    bool found = false;
    for (uint32_t i = 0; MONTHS[i] != '\0'; i++) {
        if (MONTHS[i] == s[8]) {
            month = i;
            found = true;
            break;
        }
    }
    if (!found) {
        return E_DATE;
    }
    // Positions 10-11 are the day of birth.
    uint32_t day = digit(s[9]) * 10 + digit(s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!is_month_day(month + 1, day)) {
        return E_DATE;
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    uint32_t sum = 0;
    for (size_t i = 0; i < 15; i++) {
        unsigned char c = (unsigned char)s[i];
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        unsigned char value = (unsigned char)(is_digit(s[i]) ? c - '0' : c - 'A');
        sum += i % 2 == 0 ? ODD[value] : (uint32_t)value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return (uint32_t)((unsigned char)s[15] - 'A') == sum % 26 ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        if (value[i] != ' ') {
            emit(out, out_size, len++, value[i]);
        }
    }
    return len;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("RSSMRA62B25E205I", E_OK);
    expect("RSSMRA62B25E205Y", E_CHECKSUM);
}

static void test_checks_female_day_and_omocodia(void) {
    expect("RSSMRA85T50A562W", E_OK);
    expect("RSSMRA85T10A56NH", E_OK);
    expect("RSSMRA85G10A562S", E_DATE);
    expect("RSSMRA85B70A562S", E_DATE);
    expect("RSSMRA85T101562S", E_STRUCTURE);
}
