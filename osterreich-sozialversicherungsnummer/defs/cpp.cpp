// ==== osterreich-sozialversicherungsnummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    const auto d = digits_of(s);
    // Serial numbers never start with 0 (Structure).
    if (d[0] == 0) {
        return error_kind::structure;
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!is_month_day(field(s.substr(6, 2)), field(s.substr(4, 2)))) {
        return error_kind::date;
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    const long long remainder = weighted_sum(d, {3, 7, 9, 0, 5, 8, 4, 2, 1, 6}) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    if (remainder != 10 && remainder == d[3]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0237010180", error_kind::structure);
}
