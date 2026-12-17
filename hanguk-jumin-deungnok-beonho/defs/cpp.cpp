// ==== hanguk-jumin-deungnok-beonho
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters), thirteen of them (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    long long century = 2000;
    if (s[6] == '9' || s[6] == '0') {
        century = 1800;
    } else if (s[6] == '1' || s[6] == '2' || s[6] == '5' || s[6] == '6') {
        century = 1900;
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (is_calendar_date(century + field(s.substr(0, 2)), field(s.substr(2, 2)), field(s.substr(4, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_uses_the_century_digit() {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", std::nullopt);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", error_kind::date);
}

void test_covers_worked_cases() {
    expect("800101123456", error_kind::length);
}
