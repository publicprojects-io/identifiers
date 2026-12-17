// ==== mexico-clave-unica-de-registro-de-poblacion
// Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
// 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
static uint32_t curp_value(char c) {
    if (is_digit(c)) {
        return (uint32_t)(c - '0');
    }
    if (c >= 'A' && c <= 'N') {
        return (uint32_t)(c - 'A') + 10;
    }
    return (uint32_t)(c - 'A') + 11;
}
static E validate_compact(const char *s, size_t n) {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if (n == 0) {
        return E_CHARACTERS;
    }
    for (size_t i = 0; i < n; i++) {
        if (is_digit(s[i]) || is_upper_letter(s[i])) {
            continue;
        }
        // Ñ is U+00D1, the two bytes C3 91 in UTF-8.
        if ((unsigned char)s[i] == 0xC3 && i + 1 < n && (unsigned char)s[i + 1] == 0x91) {
            i++;
            continue;
        }
        return E_CHARACTERS;
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (char_count(s, n) != 18) {
        return E_LENGTH;
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if (!is_ascii(s, n)) {
        return E_STRUCTURE;
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    bool shape = is_upper(s, 4)
        && is_digits(s + 4, 6)
        && (s[10] == 'H' || s[10] == 'M' || s[10] == 'X')
        && is_upper(s + 11, 5)
        && is_upper_alnum(s + 16, 1)
        && is_digit(s[17]);
    // A character of the right kind in the wrong place is Structure.
    if (!shape) {
        return E_STRUCTURE;
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!is_month_day(field(s + 6, 2), field(s + 8, 2))) {
        return E_DATE;
    }
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    uint32_t sum = 0;
    for (size_t i = 0; i < 17; i++) {
        sum += curp_value(s[i]) * (uint32_t)(18 - i);
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - sum % 10) % 10 == (uint32_t)(s[17] - '0') ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // A CURP has no separators to strip, so the value is used exactly as given.
    for (size_t i = 0; i < length; i++) {
        emit(out, out_size, i, value[i]);
    }
    return length;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("GODE561231HDFRRN0", E_LENGTH);
    expect("0ODE561231HDFRRN00", E_STRUCTURE);
    expect("GODE560231HDFRRN00", E_DATE);
    expect("AODE561231HDFRRN00", E_CHECKSUM);
}

static void test_checks_sex_letter_and_enye(void) {
    expect("GODE560229XDFRRN04", E_OK);
    expect("GODE561231\303\221DFRRN00", E_STRUCTURE);
    expect("GODE561231ZDFRRN00", E_STRUCTURE);
}
