// ==== uganda-national-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // A NIN is exactly fourteen characters.
    if (s.size() != 14) {
        return error_kind::length;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if (is_upper(s.substr(0, 2)) && is_digits(s.substr(2, 8))) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("CM90123456ABC", error_kind::length);
    expect("C190123456ABCD", error_kind::structure);
    expect("CM9012345AABCD", error_kind::structure);
    expect("CF85012345678X", std::nullopt);
}
