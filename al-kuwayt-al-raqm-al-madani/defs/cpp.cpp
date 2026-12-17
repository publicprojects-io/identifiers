// ==== al-kuwayt-al-raqm-al-madani
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A Civil ID number is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    const auto d = digits_of(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d[0] < 2 || d[0] > 3) {
        return error_kind::structure;
    }
    // Map 2 to 1900 and 3 to 2000.
    const long long century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!is_calendar_date(century + field(s.substr(1, 2)), field(s.substr(3, 2)), field(s.substr(5, 2)))) {
        return error_kind::date;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    const long long check = 11 - weighted_sum(d, {2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if (check < 10 && check == d[11]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("29001150123", error_kind::length);
    expect("190011501239", error_kind::structure);
    expect("290013501239", error_kind::date);
    expect("290011501238", error_kind::checksum);
    expect("290011501247", std::nullopt);
    expect("000000000027", error_kind::structure);
}
