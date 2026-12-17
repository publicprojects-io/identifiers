// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
static E validate_compact(const char *s, size_t n) {
    // A personal identification number (PIN) is fourteen digits.
    E r = check_digits(s, n, (const size_t[]){14}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return E_STRUCTURE;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if (is_calendar_date(field(s + 5, 4), field(s + 3, 2), field(s + 1, 2))) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("2150119901001", E_LENGTH);
    expect("01501199010012", E_STRUCTURE);
    expect("23002199010012", E_DATE);
    expect("12902200050011", E_OK);
}
