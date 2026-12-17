// ==== mongol-registriin-dugaar
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү. Each is
    // two bytes in UTF-8.
    static constexpr std::string_view letters = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    // True when the two bytes at i spell one of the letters.
    const auto letter_at = [&s](std::size_t i) {
        if (i + 1 >= s.size()) {
            return false;
        }
        for (std::size_t j = 0; j + 1 < letters.size(); j += 2) {
            if (letters[j] == s[i] && letters[j + 1] == s[i + 1]) {
                return true;
            }
        }
        return false;
    };
    // Walk the characters: an ASCII digit is one byte, a letter two. Each entry records
    // whether that character is a letter, and the digits are kept in order.
    std::vector<bool> is_letter;
    std::string digits;
    std::size_t i = 0;
    while (i < s.size()) {
        if (is_ascii_digit(s[i])) {
            is_letter.push_back(false);
            digits.push_back(s[i]);
            i += 1;
        } else if (letter_at(i)) {
            is_letter.push_back(true);
            i += 2;
        } else {
            // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear;
            // anything else is Characters.
            return error_kind::characters;
        }
    }
    // An empty value fails too.
    if (is_letter.empty()) {
        return error_kind::characters;
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (is_letter.size() != 10) {
        return error_kind::length;
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    bool shape = is_letter[0] && is_letter[1];
    for (std::size_t k = 2; k < is_letter.size(); ++k) {
        if (is_letter[k]) {
            shape = false;
        }
    }
    if (!shape) {
        return error_kind::structure;
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    const std::string_view d = digits;
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    long long month = field(d.substr(2, 2));
    long long year = 1900 + field(d.substr(0, 2));
    if (month > 20) {
        year = 2000 + field(d.substr(0, 2));
        month -= 20;
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    if (is_calendar_date(year, month, field(d.substr(4, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_covers_worked_cases() {
    expect("УБ9001011", error_kind::length);
    expect("У190010112", error_kind::structure);
    expect("УБ90130112", error_kind::date);
    expect("ӨҮ02270934", std::nullopt);
    expect("уб90010112", error_kind::characters);
    expect("UB90010112", error_kind::characters);
}
