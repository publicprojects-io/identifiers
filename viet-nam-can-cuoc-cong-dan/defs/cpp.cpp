// ==== viet-nam-can-cuoc-cong-dan
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return check_digits(s, {12});
}
// TESTS
void test_covers_worked_cases() {
    expect("00108012345", error_kind::length);
}
