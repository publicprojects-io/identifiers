// ==== malaysia-kad-pengenalan
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A MyKad number is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    if (is_month_day(field(s.substr(2, 2)), field(s.substr(4, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_checks_month_day_and_leap_day() {
    expect("800101-14-5678", std::nullopt);
    expect("990229-14-5678", std::nullopt);
    expect("800230-14-5678", error_kind::date);
}
