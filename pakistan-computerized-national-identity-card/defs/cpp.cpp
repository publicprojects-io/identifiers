// ==== pakistan-computerized-national-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters), thirteen of them (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (s[0] >= '1' && s[0] <= '7') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("352021234567", error_kind::length);
    expect("0520212345671", error_kind::structure);
}
