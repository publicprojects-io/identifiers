// ==== france-numero-d-identification-au-repertoire
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (s.empty()) {
        return error_kind::characters;
    }
    for (char c : s) {
        if (!(is_ascii_digit(c) || c == 'A' || c == 'B')) {
            return error_kind::characters;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (s.size() != 15) {
        return error_kind::length;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const std::string_view department = s.substr(5, 2);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!is_digits(s.substr(0, 5)) ||
        !(is_digits(department) || department == "2A" || department == "2B") ||
        !is_digits(s.substr(7))) {
        return error_kind::structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    // Only the department can hold a letter at this point, so only it needs replacing.
    std::string_view dep = department;
    if (dep == "2A") {
        dep = "19";
    } else if (dep == "2B") {
        dep = "18";
    }
    std::string body(s.substr(0, 5));
    body += dep;
    body += s.substr(7, 6);
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if (97 - modulo(body, 97) == number(s.substr(13))) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("A55081416802538", error_kind::structure);
    expect("055081416802538", error_kind::checksum);
}
