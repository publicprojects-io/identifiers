// ==== malta-passport-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: seven digits. No check digit is applied because none is published.
    return check_digits(s, {7});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456", error_kind::length);
}
