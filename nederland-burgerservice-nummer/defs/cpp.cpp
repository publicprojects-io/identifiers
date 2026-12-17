// ==== nederland-burgerservice-nummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly nine (else Length).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Signed digit values, because the last digit has a negative weight.
    const auto d = digits_of(s);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    const long long sum = weighted_sum(d, {9, 8, 7, 6, 5, 4, 3, 2, -1});
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    if (sum % 11 == 0 && sum != 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_elfproef_and_rejects_all_zeros() {
    expect("111222333", std::nullopt);
    expect("000000000", error_kind::checksum);
    expect("111222334", error_kind::checksum);
}
