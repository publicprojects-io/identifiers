// ==== espana-tarjeta-sanitaria-individual
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (s.size() >= 8 && s.size() <= 16) {
        return std::nullopt;
    }
    return error_kind::length;
}
// TESTS
void test_covers_worked_cases() {
    expect("00000000000000000000", error_kind::length);
}
