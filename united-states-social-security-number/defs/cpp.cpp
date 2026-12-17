// ==== united-states-social-security-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An SSN is nine digits.
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Digits 1-3 are the area number.
    const long long area = field(s.substr(0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || s.substr(3, 2) == "00" || s.substr(5) == "0000") {
        return error_kind::structure;
    }
    return std::nullopt;
}
// TESTS
void test_checks_excluded_area_group_and_serial() {
    expect("123-45-6789", std::nullopt);
    expect("000-45-6789", error_kind::structure);
    expect("666-45-6789", error_kind::structure);
    expect("900-45-6789", error_kind::structure);
    expect("123-00-6789", error_kind::structure);
    expect("123-45-0000", error_kind::structure);
}
