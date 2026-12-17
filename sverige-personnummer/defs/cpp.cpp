// ==== sverige-personnummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), ten or twelve of them (else Length).
    if (auto e = check_digits(s, {10, 12})) {
        return e;
    }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    const std::string_view ten = s.size() == 12 ? s.substr(2) : s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    const long long mm = field(ten.substr(2, 2));
    long long dd = field(ten.substr(4, 2));
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) {
        dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    const bool date_ok = s.size() == 12 ? is_calendar_date(field(s.substr(0, 4)), mm, dd)
                                        : (mm >= 1 && mm <= 12 && dd >= 1 && dd <= 31);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return error_kind::date;
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    if (luhn_valid(ten)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
inline std::string compact_unchecked(std::string_view value) {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    const std::string stripped = strip_separators(value);
    std::string out;
    out.reserve(stripped.size());
    for (char c : stripped) {
        if (c != '+') {
            out.push_back(c);
        }
    }
    return out;
}
// TESTS
void test_checks_plus_coordination_and_leap_years() {
    expect("811218+9876", std::nullopt);
    expect("811278-9873", std::nullopt);
    expect("20000229-2399", std::nullopt);
    expect("19000229-2399", error_kind::date);
    expect("19811218-9877", error_kind::checksum);
}
