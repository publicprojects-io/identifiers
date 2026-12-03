// ==== nhs-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    const auto d = digits_of(s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    const long long remainder = weighted_sum(d, {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    const long long check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if (check == 10 || check != d[9]) {
        return error_kind::checksum;
    }
    // All rules passed.
    return std::nullopt;
}
// TESTS
void test_checks_modulus11_and_unissued_ten() {
    expect("9434765080", std::nullopt);
    expect("9434765030", error_kind::checksum);
    expect("9434765918", error_kind::checksum);
}

// ==== alba-community-health-index
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten of them (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!is_month_day(field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return error_kind::date;
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    const auto d = digits_of(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    const long long remainder = weighted_sum(d, {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // 11 minus the remainder, with 11 written as 0.
    const long long check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check == 10 || check != d[9]) {
        return error_kind::checksum;
    }
    // Date and check digit are both valid.
    return std::nullopt;
}
// TESTS
void test_rejects_wrong_check_and_bad_date() {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", error_kind::checksum);
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", error_kind::date);
    // Nine digits is one short of the required ten.
    expect("010101001", error_kind::length);
}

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

// ==== polska-pesel
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    const auto d = digits_of(s);
    // Positions 1-2 are the year within the century.
    const long long yy = field(s.substr(0, 2));
    // Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    const long long month_field = field(s.substr(2, 2));
    // Positions 5-6 are the day.
    const long long dd = field(s.substr(4, 2));
    // Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    // 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    // encode any century, so it is a Date error.
    long long century = 0;
    switch (month_field / 20) {
    case 0: century = 1900; break;
    case 1: century = 2000; break;
    case 2: century = 2100; break;
    case 3: century = 2200; break;
    case 4: century = 1800; break;
    default: return error_kind::date;
    }
    // With the century known, the real month is the remainder and the full date must exist
    // (leap years included); otherwise Date.
    if (!is_calendar_date(century + yy, month_field % 20, dd)) {
        return error_kind::date;
    }
    // Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    // weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    const long long check = (10 - weighted_sum(d, {1, 3, 7, 9, 1, 3, 7, 9, 1, 3}) % 10) % 10;
    // The eleventh digit must equal it; otherwise Checksum.
    if (check == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_century_offsets_and_leap_years() {
    expect("99810100006", std::nullopt);
    expect("00222900009", std::nullopt);
    expect("00610100006", std::nullopt);
    expect("00422900009", error_kind::date);
    expect("44051401358", error_kind::checksum);
}

// ==== schweiz-ahv-nummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!starts_with(s, "756")) {
        return error_kind::structure;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    const auto d = digits_of(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    long long sum = 0;
    for (std::size_t i = 0; i < 12; ++i) {
        sum += d[i] * (i % 2 == 0 ? 1 : 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    if ((10 - sum % 10) % 10 == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_country_prefix_and_ean13() {
    expect("756.9217.0706.00", std::nullopt);
    expect("755.9217.0769.85", error_kind::structure);
    expect("756.9217.0769.84", error_kind::checksum);
}

// ==== france-numero-d-identification-au-repertoire
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (s.empty()) {
        return error_kind::characters;
    }
    for (char c : s) {
        if (!(is_ascii_digit(c) || c == 'A' || c == 'B')) {
            return error_kind::characters;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (s.size() != 15) {
        return error_kind::length;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const std::string_view department = s.substr(5, 2);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!is_digits(s.substr(0, 5)) ||
        !(is_digits(department) || department == "2A" || department == "2B") ||
        !is_digits(s.substr(7))) {
        return error_kind::structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    // Only the department can hold a letter at this point, so only it needs replacing.
    std::string_view dep = department;
    if (dep == "2A") {
        dep = "19";
    } else if (dep == "2B") {
        dep = "18";
    }
    std::string body(s.substr(0, 5));
    body += dep;
    body += s.substr(7, 6);
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if (97 - modulo(body, 97) == number(s.substr(13))) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("A55081416802538", error_kind::structure);
    expect("055081416802538", error_kind::checksum);
}

// ==== turkiye-tc-kimlik-numarasi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Numbers are never issued with a leading zero (Structure).
    if (s[0] == '0') {
        return error_kind::structure;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    const auto d = digits_of(s);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    const long long odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    const long long even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if (((odd * 7 - even) % 10 + 10) % 10 != d[9]) {
        return error_kind::checksum;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    long long sum = 0;
    for (std::size_t i = 0; i < 10; ++i) {
        sum += d[i];
    }
    if (sum % 10 == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("00000000146", error_kind::structure);
    expect("20000000146", error_kind::checksum);
}

// ==== bulgaria-edinen-grazhdanski-nomer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    const auto d = digits_of(s);
    // Positions 1-2 are the year within the century.
    const long long yy = field(s.substr(0, 2));
    // Positions 3-4 are the month plus a century offset.
    const long long month_field = field(s.substr(2, 2));
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    long long century = 1900;
    long long month = month_field;
    if (month_field > 40) {
        century = 2000;
        month = month_field - 40;
    } else if (month_field > 20) {
        century = 1800;
        month = month_field - 20;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!is_calendar_date(century + yy, month, field(s.substr(4, 2)))) {
        return error_kind::date;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    const long long check = weighted_sum(d, {2, 4, 8, 5, 10, 9, 7, 3, 6}) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    if (check == d[9]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_century_months_and_remainder_ten() {
    expect("9921010012", std::nullopt);
    expect("0042290016", std::nullopt);
    expect("7501010010", std::nullopt);
    expect("0022290016", error_kind::date);
    expect("7523169264", error_kind::checksum);
}

// ==== norge-fodselsnummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    const auto d = digits_of(s);
    // Positions 1-2 are the day and 3-4 the month of birth.
    long long day = field(s.substr(0, 2));
    long long month = field(s.substr(2, 2));
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) {
        month -= 40;
    }
    // Positions 5-6 are the year within the century.
    const long long yy = field(s.substr(4, 2));
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    const long long serial = field(s.substr(6, 3));
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    long long century = 0;
    if (serial < 500) {
        century = 1900;
    } else if (serial < 750 && yy >= 54) {
        century = 1800;
    } else if (serial >= 900 && yy >= 40) {
        century = 1900;
    } else if (yy < 40) {
        century = 2000;
    } else {
        return error_kind::date;
    }
    // The resulting full date must exist, leap years included (else Date).
    if (!is_calendar_date(century + yy, month, day)) {
        return error_kind::date;
    }
    // Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    // written as 0. A result of 10 is kept as 10 so it can be rejected below.
    const auto k = [&d](const std::vector<long long>& weights) {
        const long long n = 11 - weighted_sum(d, weights) % 11;
        return n == 11 ? 0 : n;
    };
    // The first check digit (position 10) covers the nine date and individual digits.
    const long long k1 = k({3, 7, 6, 1, 8, 9, 4, 5, 2});
    // The second check digit (position 11) covers those nine plus the first check digit.
    const long long k2 = k({5, 4, 3, 2, 7, 6, 5, 4, 3, 2});
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("81010750160", error_kind::date);
    expect("11010750160", error_kind::checksum);
}

// ==== eesti-isikukood
/// The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
/// with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
/// second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
inline long long baltic_check(const std::vector<long long>& d) {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    long long check = weighted_sum(d, {1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (check == 10) {
        check = weighted_sum(d, {3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if (check == 10) {
            check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    return check;
}
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    const auto d = digits_of(s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if (!(d[0] >= 1 && d[0] <= 8)) {
        return error_kind::structure;
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    const long long century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s.substr(1, 2)), field(s.substr(3, 2)), field(s.substr(5, 2)))) {
        return error_kind::date;
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    if (baltic_check(d) == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_two_pass_modulus11_and_century() {
    expect("50002290013", std::nullopt);
    expect("37605030064", std::nullopt);
    expect("30001010060", std::nullopt);
    expect("97605030299", error_kind::structure);
    expect("10002290013", error_kind::date);
    expect("37605030290", error_kind::checksum);
}

// ==== rodne-cislo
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

// ==== magyarorszag-taj-szam
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly nine (else Length).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    const auto d = digits_of(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if (weighted_sum(d, {3, 7, 3, 7, 3, 7, 3, 7}) % 10 == d[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_alternating_three_seven_weights() {
    expect("111 111 110", std::nullopt);
    expect("123 456 788", std::nullopt);
    expect("111 111 111", error_kind::checksum);
}

// ==== rossiya-snils
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    const long long sum = weighted_sum(digits_of(s), {9, 8, 7, 6, 5, 4, 3, 2, 1});
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    long long check = 0;
    if (sum < 100) {
        check = sum;
    } else if (sum % 101 == 100) {
        check = 0;
    } else {
        check = sum % 101;
    }
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if (check == number(s.substr(9))) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_hundred_and_hundred_one_thresholds() {
    expect("112-233-445 95", std::nullopt);
    expect("22222207800", std::nullopt);
    expect("22222207900", std::nullopt);
    expect("99999999093", std::nullopt);
    expect("22222207801", error_kind::checksum);
}

// ==== suomi-henkilotunnus
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Work on bytes so single positions can be matched directly.
    bool ascii = true;
    for (char c : s) {
        if (static_cast<unsigned char>(c) >= 0x80) {
            ascii = false;
        }
    }
    // Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
    // sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
    // digits (individual number); position 11 a digit or upper-case check character.
    const bool shape = ascii && s.size() == 11 && is_digits(s.substr(0, 6)) &&
                       (s[6] == '+' || s[6] == '-' || (s[6] >= 'A' && s[6] <= 'F') ||
                        (s[6] >= 'U' && s[6] <= 'Y')) &&
                       is_digits(s.substr(7, 3)) && (is_ascii_digit(s[10]) || is_ascii_upper(s[10]));
    // A string of the right length (in characters) has a wrong character somewhere, so it is
    // reported as Characters; any other length is Length.
    if (!shape) {
        return char_count(s) == 11 ? error_kind::characters : error_kind::length;
    }
    // The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    long long century = 1900;
    if (s[6] == '+') {
        century = 1800;
    } else if (s[6] >= 'A' && s[6] <= 'F') {
        century = 2000;
    }
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s.substr(4, 2)), field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return error_kind::date;
    }
    // Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    // even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    const long long serial = field(s.substr(7, 3));
    if (serial < 2 || serial > 899) {
        return error_kind::structure;
    }
    // The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    // sign left out.
    std::string nine(s.substr(0, 6));
    nine += s.substr(7, 3);
    const long long n = number(nine);
    // The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    // are left out because they are easily confused with other characters.
    static constexpr std::string_view table = "0123456789ABCDEFHJKLMNPRSTUVWXY";
    // The remainder modulo 31 picks the character (it is always below 31).
    // Position 11 must be that character; otherwise Checksum.
    if (table[static_cast<std::size_t>(n % 31)] == s[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
inline std::string compact_unchecked(std::string_view value) {
    // Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    std::string out;
    out.reserve(value.size());
    for (char c : value) {
        if (c != ' ') {
            out.push_back(c);
        }
    }
    return out;
}
// TESTS
void test_covers_prose_example() {
    expect("311280-888Y", std::nullopt);
}

void test_checks_century_signs_serial_and_leap_year() {
    expect("131052+308T", std::nullopt);
    expect("131052U308T", std::nullopt);
    expect("290200A002C", std::nullopt);
    expect("290200+002C", error_kind::date);
    expect("131052-001B", error_kind::structure);
    expect("131052-900T", error_kind::structure);
    expect("131052-308A", error_kind::checksum);
}

// ==== italia-codice-fiscale
/// The index of byte `c` in `table`, or -1 when it is not there.
inline long long index_in(std::string_view table, char c) noexcept {
    for (std::size_t i = 0; i < table.size(); ++i) {
        if (table[i] == c) {
            return static_cast<long long>(i);
        }
    }
    return -1;
}
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    static constexpr std::string_view omocodia = "LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    static constexpr std::string_view months = "ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    static constexpr long long odd[26] = {
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    };
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Always sixteen characters (else Length).
    if (s.size() != 16) {
        return error_kind::length;
    }
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    const auto numeric = [](char c) { return is_ascii_digit(c) || index_in(omocodia, c) >= 0; };
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    const bool shape = is_upper(s.substr(0, 6)) && numeric(s[6]) && numeric(s[7]) &&
                       is_ascii_upper(s[8]) && numeric(s[9]) && numeric(s[10]) &&
                       is_ascii_upper(s[11]) && numeric(s[12]) && numeric(s[13]) &&
                       numeric(s[14]) && is_ascii_upper(s[15]);
    if (!shape) {
        return error_kind::structure;
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement.
    const auto digit = [](char c) {
        const long long i = index_in(omocodia, c);
        return i >= 0 ? i : digit_value(c);
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    const long long month = index_in(months, s[8]);
    if (month < 0) {
        return error_kind::date;
    }
    // Positions 10-11 are the day of birth.
    long long day = digit(s[9]) * 10 + digit(s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!is_month_day(month + 1, day)) {
        return error_kind::date;
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the odd table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    long long sum = 0;
    for (std::size_t i = 0; i < 15; ++i) {
        const char c = s[i];
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        const long long value = is_ascii_digit(c) ? digit_value(c) : static_cast<long long>(c) - 'A';
        sum += i % 2 == 0 ? odd[static_cast<std::size_t>(value)] : value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    if (static_cast<long long>(s[15]) - 'A' == sum % 26) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
inline std::string compact_unchecked(std::string_view value) {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    std::string out;
    out.reserve(value.size());
    for (char c : value) {
        if (c != ' ') {
            out.push_back(c);
        }
    }
    return out;
}
// TESTS
void test_covers_worked_cases() {
    expect("RSSMRA62B25E205I", std::nullopt);
    expect("RSSMRA62B25E205Y", error_kind::checksum);
}

void test_checks_female_day_and_omocodia() {
    expect("RSSMRA85T50A562W", std::nullopt);
    expect("RSSMRA85T10A56NH", std::nullopt);
    expect("RSSMRA85G10A562S", error_kind::date);
    expect("RSSMRA85B70A562S", error_kind::date);
    expect("RSSMRA85T101562S", error_kind::structure);
}

// ==== portugal-numero-de-identificacao-fiscal
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly nine (else Length).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    const auto d = digits_of(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    const long long check = 11 - weighted_sum(d, {9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    if ((check >= 10 ? 0 : check) == d[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_ten_and_eleven_map_to_zero() {
    expect("123456789", std::nullopt);
    expect("200000080", std::nullopt);
    expect("200000020", std::nullopt);
    expect("123456780", error_kind::checksum);
}

// ==== latvija-personas-kods
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (starts_with(s, "32")) {
        return std::nullopt;
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    const auto d = digits_of(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (d[6] > 2) {
        return error_kind::structure;
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    const long long century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s.substr(4, 2)), field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return error_kind::date;
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    const long long sum = weighted_sum(d, {1, 6, 3, 7, 9, 10, 5, 8, 4, 2});
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    const long long check = (((1101 - sum) % 11) + 11) % 11 % 10;
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_modern_prefix_and_legacy_century() {
    expect("32009999999", std::nullopt);
    expect("290200-20017", std::nullopt);
    expect("290200-00017", error_kind::date);
    expect("161175-39997", error_kind::structure);
    expect("161175-19998", error_kind::checksum);
}

// ==== lietuva-asmens-kodas
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    const auto d = digits_of(s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (!(d[0] >= 1 && d[0] <= 6)) {
        return error_kind::structure;
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    const long long century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s.substr(1, 2)), field(s.substr(3, 2)), field(s.substr(5, 2)))) {
        return error_kind::date;
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    long long check = weighted_sum(d, {1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10) {
        check = weighted_sum(d, {3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check == 10) {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("03309240064", error_kind::structure);
    expect("33319240064", error_kind::date);
    expect("13309240064", error_kind::checksum);
}

// ==== hrvatska-osobni-identifikacijski-broj
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    // date or other meaning, so the check is the only rule.
    const auto d = digits_of(s);
    // ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    // 10 (with 0 replaced by 10), then double modulo 11.
    long long a = 10;
    for (std::size_t i = 0; i < 10; ++i) {
        // Add the digit modulo 10.
        a = (a + d[i]) % 10;
        // Use 10 instead of 0, so the doubling below never collapses to 0.
        if (a == 0) {
            a = 10;
        }
        // Double modulo 11.
        a = a * 2 % 11;
    }
    // The check digit is 11 minus the final value, with 10 written as 0.
    const long long check = 11 - a == 10 ? 0 : 11 - a;
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_iso7064_mod_11_10() {
    expect("69435151530", std::nullopt);
    expect("10000000000", std::nullopt);
    expect("69435151531", error_kind::checksum);
}

// ==== slovenija-emso
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    const auto d = digits_of(s);
    // Positions 5-7 are the last three digits of the year of birth.
    const long long yyy = field(s.substr(4, 3));
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    const long long year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(year, field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return error_kind::date;
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    long long check = 11 - weighted_sum(d, {7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    if (check != 10 && check == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_millennium_year_and_unissued_ten() {
    expect("2902000500004", std::nullopt);
    expect("0101006500030", std::nullopt);
    expect("0101006500090", error_kind::checksum);
    expect("2902900500004", error_kind::date);
}

// ==== romania-cod-numeric-personal
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    const auto d = digits_of(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0) {
        return error_kind::structure;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    const long long county = field(s.substr(7, 2));
    if (!((county >= 1 && county <= 46) || county == 51 || county == 52)) {
        return error_kind::structure;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    const long long month = field(s.substr(3, 2));
    const long long day = field(s.substr(5, 2));
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    long long century = 0;
    switch (d[0]) {
    case 1: case 2: century = 1900; break;
    case 3: case 4: century = 1800; break;
    case 5: case 6: century = 2000; break;
    default: century = 0; break;
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    const bool date_ok = century != 0 ? is_calendar_date(century + field(s.substr(1, 2)), month, day)
                                      : is_month_day(month, day);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return error_kind::date;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    const long long remainder = weighted_sum(d, {2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9}) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    if ((remainder == 10 ? 1 : remainder) == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_counties_foreigners_and_remainder_ten() {
    expect("5000229510010", std::nullopt);
    expect("7990229010012", std::nullopt);
    expect("1800101010041", std::nullopt);
    expect("0800101221144", error_kind::structure);
    expect("1800101471144", error_kind::structure);
    expect("3000229010010", error_kind::date);
    expect("1800101221145", error_kind::checksum);
}

// ==== osterreich-sozialversicherungsnummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    const auto d = digits_of(s);
    // Serial numbers never start with 0 (Structure).
    if (d[0] == 0) {
        return error_kind::structure;
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!is_month_day(field(s.substr(6, 2)), field(s.substr(4, 2)))) {
        return error_kind::date;
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    const long long remainder = weighted_sum(d, {3, 7, 9, 0, 5, 8, 4, 2, 1, 6}) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    if (remainder != 10 && remainder == d[3]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0237010180", error_kind::structure);
}

// ==== island-kennitala
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    const auto d = digits_of(s);
    // The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    // value is not used (Structure).
    long long century = 0;
    switch (d[9]) {
    case 8: century = 1800; break;
    case 9: century = 1900; break;
    case 0: century = 2000; break;
    default: return error_kind::structure;
    }
    // Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    long long day = field(s.substr(0, 2));
    // Remove the organisation offset to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // Positions 5-6 year and 3-4 month; the full date must exist (else Date).
    if (!is_calendar_date(century + field(s.substr(4, 2)), field(s.substr(2, 2)), day)) {
        return error_kind::date;
    }
    // Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    // remainder modulo 11, with 11 written as 0.
    long long check = 11 - weighted_sum(d, {3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
    if (check != 10 && check == d[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_organisation_day_century_and_ten() {
    expect("5201740019", std::nullopt);
    expect("2902000080", std::nullopt);
    expect("1201740709", error_kind::checksum);
    expect("1201743391", error_kind::structure);
    expect("2902000088", error_kind::date);
}

// ==== deutschland-krankenversichertennummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Always ten characters (else Length).
    if (s.size() != 10) {
        return error_kind::length;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!is_ascii_upper(s[0]) || !is_digits(s.substr(1))) {
        return error_kind::structure;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    const long long position = static_cast<long long>(s[0]) - 'A' + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    std::vector<long long> digits = {position / 10, position % 10};
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    for (long long n : digits_of(s.substr(1, 8))) {
        digits.push_back(n);
    }
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    long long sum = 0;
    for (std::size_t i = 0; i < digits.size(); ++i) {
        const long long product = digits[i] * (i % 2 == 0 ? 1 : 2);
        sum += product / 10 + product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    if (sum % 10 == digit_value(s[9])) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0123456780", error_kind::structure);
}

// ==== polska-numer-identyfikacji-podatkowej
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    const auto d = digits_of(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    const long long remainder = weighted_sum(d, {6, 5, 7, 2, 3, 4, 5, 6, 7}) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    if (remainder != 10 && remainder == d[9]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0234563218", error_kind::checksum);
}

// ==== united-kingdom-national-insurance-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.size() != 9) {
        return error_kind::length;
    }
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    const auto first_ok = [](char c) {
        return is_ascii_upper(c) && c != 'D' && c != 'F' && c != 'I' && c != 'Q' && c != 'U' && c != 'V';
    };
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    const bool shape = first_ok(s[0]) && first_ok(s[1]) && s[1] != 'O' &&
                       is_digits(s.substr(2, 6)) && s[8] >= 'A' && s[8] <= 'D';
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || one_of_str(s.substr(0, 2), {"BG", "GB", "KN", "NK", "NT", "TN", "ZZ"})) {
        return error_kind::structure;
    }
    // There is no check digit, so the shape is all that can be verified.
    return std::nullopt;
}
// TESTS
void test_covers_prose_example() {
    expect("AB123456A", std::nullopt);
}

// ==== danmark-personnummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Positions 5-6 are the year within the century.
    const long long yy = field(s.substr(4, 2));
    // Position 7, the first of the four serial digits, encodes the century.
    const long long d7 = field(s.substr(6, 1));
    // CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    // 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    long long century = 0;
    if (d7 <= 3) {
        century = 1900;
    } else if (d7 == 4 || d7 == 9) {
        century = yy <= 36 ? 2000 : 1900;
    } else {
        century = yy <= 57 ? 2000 : 1800;
    }
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    // (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    // no checksum is enforced.
    if (is_calendar_date(century + yy, field(s.substr(2, 2)), field(s.substr(0, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_checks_seventh_digit_century_matrix() {
    expect("290200-4000", std::nullopt);
    expect("290200-0000", error_kind::date);
    expect("290258-5000", error_kind::date);
    expect("290240-9000", std::nullopt);
}

// ==== espana-codigo-de-identificacion-fiscal
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (s.size() != 9) {
        return error_kind::length;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!is_digits(s.substr(0, 8)) || !is_ascii_upper(s[8])) {
        return error_kind::structure;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    static constexpr std::string_view table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    const auto index = static_cast<std::size_t>(number(s.substr(0, 8)) % 23);
    // Position 9 must be that letter; otherwise Checksum.
    if (table[index] == s[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("99111222J", std::nullopt);
    expect("99111222M", error_kind::checksum);
}

// ==== nederland-burgerservice-nummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly nine (else Length).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Signed digit values, because the last digit has a negative weight.
    const auto d = digits_of(s);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    const long long sum = weighted_sum(d, {9, 8, 7, 6, 5, 4, 3, 2, -1});
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    if (sum % 11 == 0 && sum != 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_elfproef_and_rejects_all_zeros() {
    expect("111222333", std::nullopt);
    expect("000000000", error_kind::checksum);
    expect("111222334", error_kind::checksum);
}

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
