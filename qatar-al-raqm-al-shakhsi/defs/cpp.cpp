// ==== qatar-al-raqm-al-shakhsi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A QID is eleven digits.
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if (s[0] == '2' || s[0] == '3') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("2856341234", error_kind::length);
    expect("18563412345", error_kind::structure);
}
