// ==== alba-community-health-index
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten of them (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!is_month_day(field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return error_kind::date;
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    const auto d = digits_of(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    const long long remainder = weighted_sum(d, {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // 11 minus the remainder, with 11 written as 0.
    const long long check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check == 10 || check != d[9]) {
        return error_kind::checksum;
    }
    // Date and check digit are both valid.
    return std::nullopt;
}
// TESTS
void test_rejects_wrong_check_and_bad_date() {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", error_kind::checksum);
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", error_kind::date);
    // Nine digits is one short of the required ten.
    expect("010101001", error_kind::length);
}
