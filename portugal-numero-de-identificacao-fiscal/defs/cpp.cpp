// ==== portugal-numero-de-identificacao-fiscal
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly nine (else Length).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    const auto d = digits_of(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    const long long check = 11 - weighted_sum(d, {9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    if ((check >= 10 ? 0 : check) == d[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_ten_and_eleven_map_to_zero() {
    expect("123456789", std::nullopt);
    expect("200000080", std::nullopt);
    expect("200000020", std::nullopt);
    expect("123456780", error_kind::checksum);
}
