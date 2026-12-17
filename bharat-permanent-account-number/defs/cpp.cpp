// ==== bharat-permanent-account-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // A PAN is exactly ten characters.
    if (s.size() != 10) {
        return error_kind::length;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(is_upper(s.substr(0, 5)) && is_digits(s.substr(5, 4)) && is_upper(s.substr(9)))) {
        return error_kind::structure;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    static constexpr std::string_view statuses = "ABCFGHJLPT";
    bool status = false;
    for (std::size_t i = 0; i < statuses.size(); ++i) {
        if (statuses[i] == s[3]) {
            status = true;
        }
    }
    if (status && field(s.substr(5, 4)) != 0) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("ABCPE1234", error_kind::length);
    expect("ABCPE12345", error_kind::structure);
    expect("ABCXE1234F", error_kind::structure);
    expect("ABCPE0000F", error_kind::structure);
    expect("ABCCE1234F", std::nullopt);
}
