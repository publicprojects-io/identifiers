// ==== hong-kong-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The number of leading letters: one for most cards, two for some later series.
    std::size_t letters = 0;
    while (letters < s.size() && is_ascii_upper(s[letters])) {
        ++letters;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    const char last = s[s.size() - 1];
    const bool shape = letters >= 1 && letters <= 2
        && s.size() == letters + 7
        && is_digits(s.substr(letters, 6))
        && (is_ascii_digit(last) || last == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        if (s.size() >= 8 && s.size() <= 9) {
            return error_kind::structure;
        }
        return error_kind::length;
    }
    // Letter values: A is 10 through Z at 35.
    const auto letter = [](char c) -> long long { return c - 'A' + 10; };
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    std::vector<long long> values = {letters == 1 ? 36 : letter(s[0]), letter(s[letters - 1])};
    // Then the six digits, giving eight values in all.
    for (long long d : digits_of(s.substr(letters, 6))) {
        values.push_back(d);
    }
    // The eight values are weighted 9 down to 2 from the left.
    const long long sum = weighted_sum(values, {9, 8, 7, 6, 5, 4, 3, 2});
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    const long long n = 11 - sum % 11;
    const char expected = n == 11 ? '0' : n == 10 ? 'A' : static_cast<char>('0' + n);
    // The computed character must equal the last character, else Checksum.
    if (expected == last) {
        return std::nullopt;
    }
    return error_kind::checksum;
}

inline std::string compact_unchecked(std::string_view value) {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    const std::string stripped = strip_separators(value);
    std::string out;
    out.reserve(stripped.size());
    for (char c : stripped) {
        if (c != '(' && c != ')') {
            out.push_back(c);
        }
    }
    return out;
}
// TESTS
void test_checks_one_and_two_letter_prefixes() {
    expect("A123456(3)", std::nullopt);
    expect("AB123402(A)", std::nullopt);
    expect("A123404(0)", std::nullopt);
    expect("ABC12345(6)", error_kind::structure);
    expect("A123456(B)", error_kind::structure);
    expect("A123456(4)", error_kind::checksum);
}
