// ==== qazaqstan-zheke-saikestendiru-nomiri
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An IIN is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    const auto d = digits_of(s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6) {
        return error_kind::structure;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    const long long century = 1800 + (d[6] - 1) / 2 * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!is_calendar_date(century + field(s.substr(0, 2)), field(s.substr(2, 2)), field(s.substr(4, 2)))) {
        return error_kind::date;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    long long check = weighted_sum(d, {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10) {
        check = weighted_sum(d, {3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2}) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    if (check != 10 && check == d[11]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("050101300016", error_kind::checksum);
}
