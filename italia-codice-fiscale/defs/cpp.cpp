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
