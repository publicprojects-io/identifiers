// ==== liechtenstein-national-identity-card-number
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits: a
/// non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
/// and letters and digits in the wrong places are Structure.
inline std::optional<error_kind> letters_then_digits(std::string_view s, std::size_t letters, std::size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The total length is fixed by the layout.
    if (s.size() != letters + digits) {
        return error_kind::length;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s.substr(0, letters)) && is_digits(s.substr(letters))) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (!letters_then_digits(s, 2, 8)) {
        return std::nullopt;
    }
    return letters_then_digits(s, 2, 9);
}
// TESTS
void test_covers_worked_cases() {
    expect("ID0221435860", error_kind::length);
    expect("0D022143586", error_kind::structure);
}
