// ==== romania-cod-numeric-personal
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    uint32_t d[13];
    digits_of(s, n, d);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0) {
        return E_STRUCTURE;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    uint32_t county = field(s + 7, 2);
    if (!((county >= 1 && county <= 46) || county == 51 || county == 52)) {
        return E_STRUCTURE;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    uint32_t month = field(s + 3, 2);
    uint32_t day = field(s + 5, 2);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    uint32_t century = 0;
    switch (d[0]) {
    case 1: case 2: century = 1900; break;
    case 3: case 4: century = 1800; break;
    case 5: case 6: century = 2000; break;
    default: century = 0; break;
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    bool date_ok = century != 0 ? is_calendar_date(century + field(s + 1, 2), month, day)
                                : is_month_day(month, day);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return E_DATE;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    uint32_t remainder = weighted_sum(d, 13, (const uint32_t[]){2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9}, 12) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder == 10 ? 1 : remainder) == d[12] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_counties_foreigners_and_remainder_ten(void) {
    expect("5000229510010", E_OK);
    expect("7990229010012", E_OK);
    expect("1800101010041", E_OK);
    expect("0800101221144", E_STRUCTURE);
    expect("1800101471144", E_STRUCTURE);
    expect("3000229010010", E_DATE);
    expect("1800101221145", E_CHECKSUM);
}
