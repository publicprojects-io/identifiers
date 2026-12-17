// ==== sverige-personnummer
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), ten or twelve of them (else Length).
    E r = check_digits(s, n, (const size_t[]){10, 12}, 2);
    if (r != E_OK) {
        return r;
    }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    const char *ten = n == 12 ? s + 2 : s;
    size_t tn = n == 12 ? n - 2 : n;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    uint32_t mm = field(ten + 2, 2);
    uint32_t dd = field(ten + 4, 2);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) {
        dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    bool date_ok = n == 12 ? is_calendar_date(field(s, 4), mm, dd)
                           : (mm >= 1 && mm <= 12) && (dd >= 1 && dd <= 31);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return E_DATE;
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return luhn_valid(ten, tn) ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/' && c != '+') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}
// TESTS
static void test_checks_plus_coordination_and_leap_years(void) {
    expect("811218+9876", E_OK);
    expect("811278-9873", E_OK);
    expect("20000229-2399", E_OK);
    expect("19000229-2399", E_DATE);
    expect("19811218-9877", E_CHECKSUM);
}
