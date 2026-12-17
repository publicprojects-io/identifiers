// ==== indonesia-nomor-induk-kependudukan
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A NIK is sixteen digits.
    if (auto e = check_digits(s, {16})) {
        return e;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.substr(0, 2) == "00") {
        return error_kind::structure;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    long long day = field(s.substr(6, 2));
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    if (is_month_day(field(s.substr(8, 2)), day)) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_covers_worked_cases() {
    expect("0071014501800001", error_kind::structure);
}
