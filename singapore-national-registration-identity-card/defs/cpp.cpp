// ==== singapore-national-registration-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.size() != 9) {
        return error_kind::length;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!(s[0] == 'S' || s[0] == 'T' || s[0] == 'F' || s[0] == 'G') || !is_digits(s.substr(1, 7))
        || !is_ascii_upper(s[8])) {
        return error_kind::structure;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    const long long offset = s[0] == 'T' || s[0] == 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    const long long sum = weighted_sum(digits_of(s.substr(1, 7)), {2, 7, 6, 5, 4, 3, 2}) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const std::string_view table = s[0] == 'S' || s[0] == 'T' ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    if (table[static_cast<std::size_t>(sum % 11)] == s[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("S1234567", error_kind::length);
    expect("01234567D", error_kind::structure);
    expect("F1234567D", error_kind::checksum);
}
