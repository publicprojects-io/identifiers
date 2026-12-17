// ==== belgique-numero-de-registre-national
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    const long long month = field(s.substr(2, 2));
    const long long day = field(s.substr(4, 2));
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 && !(month >= 20 && month <= 32) && !(month >= 40 && month <= 52)) {
        return error_kind::date;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) {
        return error_kind::date;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (field(s.substr(6, 3)) == 0) {
        return error_kind::structure;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    const long long check = number(s.substr(9));
    const long long base = number(s.substr(0, 9));
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    const auto expected = [](long long n) { return 97 - n % 97; };
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check == expected(base) || check == expected(2000000000LL + base)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("20.01.01-001.37", std::nullopt);
}

void test_checks_century_bis_months_and_serial() {
    expect("00.01.01-001.05", std::nullopt);
    expect("85.27.30-033.71", std::nullopt);
    expect("85.47.30-033.17", std::nullopt);
    expect("85.00.00-001.38", std::nullopt);
    expect("85.13.01-001.00", error_kind::date);
    expect("85.07.30-000.61", error_kind::structure);
    expect("85.07.30-033.29", error_kind::checksum);
}
