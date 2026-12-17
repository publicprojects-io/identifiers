// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // One letter and nine digits: ten characters.
    if (s.size() != 10) {
        return error_kind::length;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!is_ascii_upper(s[0]) || !(s[1] == '1' || s[1] == '2' || s[1] == '8' || s[1] == '9')
        || !is_digits(s.substr(1))) {
        return error_kind::structure;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const std::string_view letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    long long position = 0;
    for (std::size_t i = 0; i < letters.size(); ++i) {
        if (letters[i] == s[0]) {
            position = static_cast<long long>(i);
            break;
        }
    }
    const long long code = position + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    const auto d = digits_of(s.substr(1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const long long sum = code / 10 + code % 10 * 9 + weighted_sum(d, {8, 7, 6, 5, 4, 3, 2, 1}) + d[8];
    // The total must be a multiple of 10, else Checksum.
    if (sum % 10 == 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0123456789", error_kind::structure);
    expect("B123456789", error_kind::checksum);
}
