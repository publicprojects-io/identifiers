// ==== luxembourg-matricule
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!is_calendar_date(field(s.substr(0, 4)), field(s.substr(4, 2)), field(s.substr(6, 2)))) {
        return error_kind::date;
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    const bool luhn = luhn_valid(s.substr(0, 12));
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    std::string eleven_and_last(s.substr(0, 11));
    eleven_and_last += s.substr(12);
    const bool verhoeff = verhoeff_valid(eleven_and_last);
    // Both check digits must hold; either failing is Checksum.
    if (luhn && verhoeff) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_rejects_each_check_digit() {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", error_kind::checksum);
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", error_kind::checksum);
    // Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", error_kind::date);
}

void test_covers_worked_cases() {
    expect("189312010573", error_kind::length);
}
