// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A personal identification number (PIN) is fourteen digits.
    if (auto e = check_digits(s, {14})) {
        return e;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (s[0] != '1' && s[0] != '2') {
        return error_kind::structure;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if (is_calendar_date(field(s.substr(5, 4)), field(s.substr(3, 2)), field(s.substr(1, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_covers_worked_cases() {
    expect("2150119901001", error_kind::length);
    expect("01501199010012", error_kind::structure);
    expect("23002199010012", error_kind::date);
    expect("12902200050011", std::nullopt);
}
