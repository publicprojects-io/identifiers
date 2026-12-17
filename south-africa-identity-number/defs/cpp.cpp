// ==== south-africa-identity-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A South African ID number is thirteen digits.
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!is_month_day(field(s.substr(2, 2)), field(s.substr(4, 2)))) {
        return error_kind::date;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] != '0' && s[10] != '1') {
        return error_kind::structure;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("8001015009287", error_kind::structure);
}
