// ==== pilipinas-philsys-card-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return check_digits(s, {16});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456789012", error_kind::length);
}
