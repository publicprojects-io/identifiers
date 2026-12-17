// ==== espana-codigo-de-identificacion-fiscal
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (s.size() != 9) {
        return error_kind::length;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!is_digits(s.substr(0, 8)) || !is_ascii_upper(s[8])) {
        return error_kind::structure;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    static constexpr std::string_view table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    const auto index = static_cast<std::size_t>(number(s.substr(0, 8)) % 23);
    // Position 9 must be that letter; otherwise Checksum.
    if (table[index] == s[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("99111222J", std::nullopt);
    expect("99111222M", error_kind::checksum);
}
