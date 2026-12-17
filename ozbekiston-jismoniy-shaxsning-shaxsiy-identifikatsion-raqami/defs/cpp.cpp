// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters), fourteen of them (else Length).
    if (auto e = check_digits(s, {14})) {
        return e;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (s[0] >= '1' && s[0] <= '6') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("3123456789012", error_kind::length);
    expect("01234567890123", error_kind::structure);
}
