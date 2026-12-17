// ==== libya-al-raqm-al-watani
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A national number is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] != '1' && s[0] != '2') {
        return error_kind::structure;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    const long long year = field(s.substr(1, 4));
    if (year >= 1900 && year <= 2099) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("11980001234", error_kind::length);
    expect("319800012345", error_kind::structure);
    expect("118800012345", error_kind::structure);
    expect("220050012345", std::nullopt);
}
