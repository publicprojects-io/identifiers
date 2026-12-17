// ==== slovensko-rodne-cislo
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    if (auto e = check_digits(s, {9, 10})) {
        return e;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    const long long yy = field(s.substr(0, 2));
    long long month = field(s.substr(2, 2));
    const long long day = field(s.substr(4, 2));
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (s.size() == 9 && yy >= 54) {
        return error_kind::structure;
    }
    // Women have 50 added to the month; remove it.
    if (month > 50) {
        month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20) {
        month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    const long long year = s.size() == 10 && yy < 54 ? 2000 + yy : 1900 + yy;
    // The full date must exist in that year (else Date).
    if (!is_calendar_date(year, month, day)) {
        return error_kind::date;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (s.size() == 9) {
        return std::nullopt;
    }
    // Positions 1-9 and the check digit in position 10.
    const long long first9 = number(s.substr(0, 9));
    const long long check = number(s.substr(9));
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (number(s) % 11 == 0 || (first9 % 11 == 10 && check == 0)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_nine_digit_overflow_month_and_mod11() {
    expect("530101/123", std::nullopt);
    expect("540101/123", error_kind::structure);
    expect("047101/0012", std::nullopt);
    expect("800101/0040", std::nullopt);
    expect("010229/0016", error_kind::date);
    expect("736028/5164", error_kind::checksum);
}
