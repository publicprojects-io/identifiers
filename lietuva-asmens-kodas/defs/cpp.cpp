// ==== lietuva-asmens-kodas
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    const auto d = digits_of(s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (!(d[0] >= 1 && d[0] <= 6)) {
        return error_kind::structure;
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    const long long century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s.substr(1, 2)), field(s.substr(3, 2)), field(s.substr(5, 2)))) {
        return error_kind::date;
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    long long check = weighted_sum(d, {1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10) {
        check = weighted_sum(d, {3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check == 10) {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("03309240064", error_kind::structure);
    expect("33319240064", error_kind::date);
    expect("13309240064", error_kind::checksum);
}
