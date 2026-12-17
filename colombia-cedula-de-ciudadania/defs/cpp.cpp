// ==== colombia-cedula-de-ciudadania
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return check_digits(s, {6, 7, 8, 9, 10});
}
// TESTS
void test_covers_worked_cases() {
    expect("10203040500", error_kind::length);
}
