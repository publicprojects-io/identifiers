// ==== iran-kod-e-melli
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A national code is ten digits (the first three identify the issuing office).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    bool same = true;
    for (char c : s) {
        if (c != s[0]) {
            same = false;
        }
    }
    if (same) {
        return error_kind::structure;
    }
    const auto d = digits_of(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    const long long remainder = weighted_sum(d, {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    const long long check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    if (check == d[9]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_repeated_digits_and_low_remainders() {
    expect("0499370899", std::nullopt);
    expect("0499370090", std::nullopt);
    expect("0499370041", std::nullopt);
    expect("1111111111", error_kind::structure);
    expect("0499370890", error_kind::checksum);
}
