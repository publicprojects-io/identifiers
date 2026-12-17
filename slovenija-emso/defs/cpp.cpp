// ==== slovenija-emso
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    const auto d = digits_of(s);
    // Positions 5-7 are the last three digits of the year of birth.
    const long long yyy = field(s.substr(4, 3));
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    const long long year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(year, field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return error_kind::date;
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    long long check = 11 - weighted_sum(d, {7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    if (check != 10 && check == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_millennium_year_and_unissued_ten() {
    expect("2902000500004", std::nullopt);
    expect("0101006500030", std::nullopt);
    expect("0101006500090", error_kind::checksum);
    expect("2902900500004", error_kind::date);
}
