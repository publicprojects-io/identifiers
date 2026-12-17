// ==== luxembourg-matricule
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!is_calendar_date(field(s, 4), field(s + 4, 2), field(s + 6, 2))) {
        return E_DATE;
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    bool luhn = luhn_valid(s, 12);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    char twelve[12];
    memcpy(twelve, s, 11);
    twelve[11] = s[12];
    bool verhoeff = verhoeff_valid(twelve, 12);
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_rejects_each_check_digit(void) {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", E_CHECKSUM);
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", E_CHECKSUM);
    // Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", E_DATE);
}

static void test_covers_worked_cases(void) {
    expect("189312010573", E_LENGTH);
}
