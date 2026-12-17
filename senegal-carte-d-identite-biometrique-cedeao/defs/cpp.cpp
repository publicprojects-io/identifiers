// ==== senegal-carte-d-identite-biometrique-cedeao
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A card number is seventeen digits.
    if (auto e = check_digits(s, {17})) {
        return e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] != '1' && s[0] != '2') {
        return error_kind::structure;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if (is_calendar_date(field(s.substr(3, 4)), field(s.substr(7, 2)), field(s.substr(9, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_covers_worked_cases() {
    expect("1011980011512345", error_kind::length);
    expect("30119800115123456", error_kind::structure);
    expect("10119800230123456", error_kind::date);
    expect("21420000229000011", std::nullopt);
}
