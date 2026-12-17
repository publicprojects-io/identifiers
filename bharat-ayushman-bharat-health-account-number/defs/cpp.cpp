// ==== bharat-ayushman-bharat-health-account-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return check_digits(s, {14});
}
// TESTS
void test_covers_worked_cases() {
    expect("1234567890123", error_kind::length);
}
