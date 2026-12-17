// ==== norge-fodselsnummer
// Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
// written as 0. A result of 10 is kept as 10 so it can be rejected below.
static uint32_t modulus11(const uint32_t *d, const uint32_t *weights, size_t count) {
    uint32_t k = 11 - weighted_sum(d, 11, weights, count) % 11;
    return k == 11 ? 0 : k;
}
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    uint32_t d[11];
    digits_of(s, n, d);
    // Positions 1-2 are the day and 3-4 the month of birth.
    uint32_t day = field(s, 2);
    uint32_t month = field(s + 2, 2);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) {
        month -= 40;
    }
    // Positions 5-6 are the year within the century.
    uint32_t yy = field(s + 4, 2);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    uint32_t serial = field(s + 6, 3);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    uint32_t century;
    if (serial < 500) {
        century = 1900;
    } else if (serial < 750 && yy >= 54) {
        century = 1800;
    } else if (serial >= 900 && yy >= 40) {
        century = 1900;
    } else if (yy < 40) {
        century = 2000;
    } else {
        return E_DATE;
    }
    // The resulting full date must exist, leap years included (else Date).
    if (!is_calendar_date(century + yy, month, day)) {
        return E_DATE;
    }
    // The first check digit (position 10) covers the nine date and individual digits.
    uint32_t k1 = modulus11(d, (const uint32_t[]){3, 7, 6, 1, 8, 9, 4, 5, 2}, 9);
    // The second check digit (position 11) covers those nine plus the first check digit.
    uint32_t k2 = modulus11(d, (const uint32_t[]){5, 4, 3, 2, 7, 6, 5, 4, 3, 2}, 10);
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("81010750160", E_DATE);
    expect("11010750160", E_CHECKSUM);
}
