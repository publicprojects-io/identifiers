// ==== sakartvelo-piradi-nomeri
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return check_digits(s, {11});
}
// TESTS
void test_covers_worked_cases() {
    expect("0100101234", error_kind::length);
}
