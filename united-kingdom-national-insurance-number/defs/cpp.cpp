// ==== united-kingdom-national-insurance-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.size() != 9) {
        return error_kind::length;
    }
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    const auto first_ok = [](char c) {
        return is_ascii_upper(c) && c != 'D' && c != 'F' && c != 'I' && c != 'Q' && c != 'U' && c != 'V';
    };
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    const bool shape = first_ok(s[0]) && first_ok(s[1]) && s[1] != 'O' &&
                       is_digits(s.substr(2, 6)) && s[8] >= 'A' && s[8] <= 'D';
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || one_of_str(s.substr(0, 2), {"BG", "GB", "KN", "NK", "NT", "TN", "ZZ"})) {
        return error_kind::structure;
    }
    // There is no check digit, so the shape is all that can be verified.
    return std::nullopt;
}
// TESTS
void test_covers_prose_example() {
    expect("AB123456A", std::nullopt);
}
