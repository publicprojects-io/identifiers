// ==== magyarorszag-taj-szam
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly nine (else Length).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    const auto d = digits_of(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if (weighted_sum(d, {3, 7, 3, 7, 3, 7, 3, 7}) % 10 == d[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_alternating_three_seven_weights() {
    expect("111 111 110", std::nullopt);
    expect("123 456 788", std::nullopt);
    expect("111 111 111", error_kind::checksum);
}
