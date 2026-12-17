// ==== al-jazair-al-raqm-al-tarifi-al-watani
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return check_digits(s, {18});
}
// TESTS
void test_covers_worked_cases() {
    expect("10900160123456001", error_kind::length);
}

// ==== al-kuwayt-al-raqm-al-madani
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A Civil ID number is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    const auto d = digits_of(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d[0] < 2 || d[0] > 3) {
        return error_kind::structure;
    }
    // Map 2 to 1900 and 3 to 2000.
    const long long century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!is_calendar_date(century + field(s.substr(1, 2)), field(s.substr(3, 2)), field(s.substr(5, 2)))) {
        return error_kind::date;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    const long long check = 11 - weighted_sum(d, {2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if (check < 10 && check == d[11]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("29001150123", error_kind::length);
    expect("190011501239", error_kind::structure);
    expect("290013501239", error_kind::date);
    expect("290011501238", error_kind::checksum);
    expect("290011501247", std::nullopt);
    expect("000000000027", error_kind::structure);
}

// ==== al-urdun-al-raqm-al-watani
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: ten digits. No check digit is applied because none is published.
    return check_digits(s, {10});
}
// TESTS
void test_covers_worked_cases() {
    expect("957101234", error_kind::length);
}

// ==== angola-bilhete-de-identidade
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Nine digits, two characters and three digits make fourteen.
    if (s.size() != 14) {
        return error_kind::length;
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    if (is_digits(s.substr(0, 9)) && is_digits(s.substr(11))) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("000000000LA00", error_kind::length);
    expect("00000000ALA000", error_kind::structure);
    expect("000000000LA00A", error_kind::structure);
    expect("12345678901000", std::nullopt);
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // A FIN is exactly seven characters.
    if (s.size() != 7) {
        return error_kind::length;
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    for (std::size_t i = 0; i < s.size(); ++i) {
        if (s[i] == 'O') {
            return error_kind::structure;
        }
    }
    return std::nullopt;
}
// TESTS
void test_covers_worked_cases() {
    expect("5VBK5V", error_kind::length);
    expect("5VBK5VO", error_kind::structure);
    expect("5VBK5V0", std::nullopt);
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A VOEN is ten digits.
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if (s[9] == '1' || s[9] == '2') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("140005742", error_kind::length);
    expect("1400057423", error_kind::structure);
    expect("1525855852", std::nullopt);
}

// ==== bharat-ayushman-bharat-health-account-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return check_digits(s, {14});
}
// TESTS
void test_covers_worked_cases() {
    expect("1234567890123", error_kind::length);
}

// ==== bharat-permanent-account-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // A PAN is exactly ten characters.
    if (s.size() != 10) {
        return error_kind::length;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(is_upper(s.substr(0, 5)) && is_digits(s.substr(5, 4)) && is_upper(s.substr(9)))) {
        return error_kind::structure;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    static constexpr std::string_view statuses = "ABCFGHJLPT";
    bool status = false;
    for (std::size_t i = 0; i < statuses.size(); ++i) {
        if (statuses[i] == s[3]) {
            status = true;
        }
    }
    if (status && field(s.substr(5, 4)) != 0) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("ABCPE1234", error_kind::length);
    expect("ABCPE12345", error_kind::structure);
    expect("ABCXE1234F", error_kind::structure);
    expect("ABCPE0000F", error_kind::structure);
    expect("ABCCE1234F", std::nullopt);
}

// ==== kenya-kra-personal-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // A KRA PIN is exactly eleven characters.
    if (s.size() != 11) {
        return error_kind::length;
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    if ((s[0] == 'A' || s[0] == 'P') && is_digits(s.substr(1, 9)) && is_ascii_upper(s[10])) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("A12345678Z", error_kind::length);
    expect("B123456789Z", error_kind::structure);
    expect("A1234567890", error_kind::structure);
    expect("P051234567Q", std::nullopt);
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A personal identification number (PIN) is fourteen digits.
    if (auto e = check_digits(s, {14})) {
        return e;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (s[0] != '1' && s[0] != '2') {
        return error_kind::structure;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if (is_calendar_date(field(s.substr(5, 4)), field(s.substr(3, 2)), field(s.substr(1, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_covers_worked_cases() {
    expect("2150119901001", error_kind::length);
    expect("01501199010012", error_kind::structure);
    expect("23002199010012", error_kind::date);
    expect("12902200050011", std::nullopt);
}

// ==== libya-al-raqm-al-watani
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A national number is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] != '1' && s[0] != '2') {
        return error_kind::structure;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    const long long year = field(s.substr(1, 4));
    if (year >= 1900 && year <= 2099) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("11980001234", error_kind::length);
    expect("319800012345", error_kind::structure);
    expect("118800012345", error_kind::structure);
    expect("220050012345", std::nullopt);
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A NUIT is nine digits.
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    const auto d = digits_of(s);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    const long long remainder = weighted_sum(d, {8, 9, 4, 5, 6, 7, 8, 9}) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    const long long check = remainder == 10 ? 1 : remainder;
    if (check == d[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("12345678", error_kind::length);
    expect("123456784", error_kind::checksum);
    expect("401626638", std::nullopt);
    expect("100000131", std::nullopt);
    expect("100000130", error_kind::checksum);
}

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

// ==== pilipinas-philsys-card-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return check_digits(s, {16});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456789012", error_kind::length);
}

// ==== qatar-al-raqm-al-shakhsi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A QID is eleven digits.
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if (s[0] == '2' || s[0] == '3') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("2856341234", error_kind::length);
    expect("18563412345", error_kind::structure);
}

// ==== sakartvelo-piradi-nomeri
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return check_digits(s, {11});
}
// TESTS
void test_covers_worked_cases() {
    expect("0100101234", error_kind::length);
}

// ==== senegal-carte-d-identite-biometrique-cedeao
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A card number is seventeen digits.
    if (auto e = check_digits(s, {17})) {
        return e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] != '1' && s[0] != '2') {
        return error_kind::structure;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if (is_calendar_date(field(s.substr(3, 4)), field(s.substr(7, 2)), field(s.substr(9, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_covers_worked_cases() {
    expect("1011980011512345", error_kind::length);
    expect("30119800115123456", error_kind::structure);
    expect("10119800230123456", error_kind::date);
    expect("21420000229000011", std::nullopt);
}

// ==== senegal-numero-d-identification-national
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Thirteen digits, or fourteen with the differentiation index.
    if (auto e = check_digits(s, {13, 14})) {
        return e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] == '1' || s[0] == '2') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("123419850123", error_kind::length);
    expect("3234198501234", error_kind::structure);
    expect("22341985012341", std::nullopt);
}

// ==== uganda-national-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // A NIN is exactly fourteen characters.
    if (s.size() != 14) {
        return error_kind::length;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if (is_upper(s.substr(0, 2)) && is_digits(s.substr(2, 8))) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("CM90123456ABC", error_kind::length);
    expect("C190123456ABCD", error_kind::structure);
    expect("CM9012345AABCD", error_kind::structure);
    expect("CF85012345678X", std::nullopt);
}

// ==== zambia-national-registration-card-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A National Registration Card number is nine digits once the slashes are removed.
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    if (s[8] >= '1' && s[8] <= '3') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("12345678", error_kind::length);
    expect("123456/78/4", error_kind::structure);
    expect("479974/11/3", std::nullopt);
}

// ==== zimbabwe-national-registration-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The check letters in order of remainder, 0 to 22.
    static constexpr std::string_view letters = "ZABCDEFGHJKLMNPQRSTVWXY";
    // Only digits and upper-case letters may appear once separators are removed.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if (s.size() < 11 || s.size() > 12) {
        return error_kind::length;
    }
    const std::size_t n = s.size();
    const char letter = s[n - 3];
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(is_digits(s.substr(0, n - 3)) && is_ascii_upper(letter) && is_digits(s.substr(n - 2)))) {
        return error_kind::structure;
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    const long long r = modulo(s.substr(0, n - 3), 23);
    const std::size_t index = r >= 0 && r < 23 ? static_cast<std::size_t>(r) : 0;
    if (letters[index] == letter) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("63123456B7", error_kind::length);
    expect("63123456778", error_kind::structure);
    expect("63-123456C78", error_kind::checksum);
    expect("70-128273H70", std::nullopt);
    expect("70-1282730L70", std::nullopt);
    expect("08-123456S08", std::nullopt);
}
