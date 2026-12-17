// ==== romania-cod-numeric-personal
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    const auto d = digits_of(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0) {
        return error_kind::structure;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    const long long county = field(s.substr(7, 2));
    if (!((county >= 1 && county <= 46) || county == 51 || county == 52)) {
        return error_kind::structure;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    const long long month = field(s.substr(3, 2));
    const long long day = field(s.substr(5, 2));
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    long long century = 0;
    switch (d[0]) {
    case 1: case 2: century = 1900; break;
    case 3: case 4: century = 1800; break;
    case 5: case 6: century = 2000; break;
    default: century = 0; break;
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    const bool date_ok = century != 0 ? is_calendar_date(century + field(s.substr(1, 2)), month, day)
                                      : is_month_day(month, day);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return error_kind::date;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    const long long remainder = weighted_sum(d, {2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9}) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    if ((remainder == 10 ? 1 : remainder) == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_counties_foreigners_and_remainder_ten() {
    expect("5000229510010", std::nullopt);
    expect("7990229010012", std::nullopt);
    expect("1800101010041", std::nullopt);
    expect("0800101221144", error_kind::structure);
    expect("1800101471144", error_kind::structure);
    expect("3000229010010", error_kind::date);
    expect("1800101221145", error_kind::checksum);
}
