// ==== eire-individual-health-identifier
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return check_digits(s, {10});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456789", error_kind::length);
}
