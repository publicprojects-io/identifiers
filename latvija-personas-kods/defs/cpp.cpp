// ==== latvija-personas-kods
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (starts_with(s, "32")) {
        return std::nullopt;
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    const auto d = digits_of(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (d[6] > 2) {
        return error_kind::structure;
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    const long long century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s.substr(4, 2)), field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return error_kind::date;
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    const long long sum = weighted_sum(d, {1, 6, 3, 7, 9, 10, 5, 8, 4, 2});
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    const long long check = (((1101 - sum) % 11) + 11) % 11 % 10;
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_modern_prefix_and_legacy_century() {
    expect("32009999999", std::nullopt);
    expect("290200-20017", std::nullopt);
    expect("290200-00017", error_kind::date);
    expect("161175-39997", error_kind::structure);
    expect("161175-19998", error_kind::checksum);
}
