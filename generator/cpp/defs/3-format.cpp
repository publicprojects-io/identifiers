// ==== aotearoa-national-health-index
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
    // A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
    static constexpr std::string_view letters = "ABCDEFGHJKLMNPQRSTUVWXYZ";
    // Anything other than digits and upper-case letters is a Characters error.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Both formats are exactly seven characters long; anything else is a Length error.
    if (s.size() != 7) {
        return error_kind::length;
    }
    // Position of the byte in the NHI alphabet, or -1 when it is not one of the 24 letters
    // (so I and O are rejected).
    const auto position = [](char c) -> long long {
        for (std::size_t i = 0; i < letters.size(); ++i) {
            if (letters[i] == c) {
                return static_cast<long long>(i);
            }
        }
        return -1;
    };
    // True when the byte is one of the 24 NHI letters.
    const auto letter = [&position](char c) { return position(c) >= 0; };
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if (!(letter(s[0]) && letter(s[1]) && letter(s[2]) && is_digits(s.substr(3, 2)))) {
        return error_kind::structure;
    }
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if (letter(s[5]) && letter(s[6])) {
        return std::nullopt;
    }
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if (!is_digits(s.substr(5, 2))) {
        return error_kind::structure;
    }
    // Value of one character: a letter is its 1-based position in the alphabet, a digit its
    // face value.
    const auto value = [&position](char c) -> long long {
        const long long i = position(c);
        return i >= 0 ? i + 1 : c - '0';
    };
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    std::vector<long long> values;
    for (std::size_t i = 0; i < 6; ++i) {
        values.push_back(value(s[i]));
    }
    const long long remainder = weighted_sum(values, {7, 6, 5, 4, 3, 2}) % 11;
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if (remainder == 0) {
        return error_kind::checksum;
    }
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    if ((11 - remainder) % 10 == digit_value(s[6])) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_the_original_format() {
    // A valid original-format number whose check digit matches.
    expect("ZZZ0024", std::nullopt);
    // Another valid number with ordinary letters, from the published test range.
    expect("ABC1235", std::nullopt);
    // The same payload as a valid number with a wrong final digit fails the check.
    expect("ZZZ0017", error_kind::checksum);
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    expect("ZZI0016", error_kind::structure);
    // Lower-case letters are not accepted.
    expect("zzz0016", error_kind::characters);
}

void test_accepts_the_new_format_shape() {
    // AAANNAX: the new format is accepted on shape alone.
    expect("ABC12DV", std::nullopt);
    // A letter then a digit at the end fits neither format.
    expect("ABC12D1", error_kind::structure);
    // The letter O is excluded from the alphabet in the new format too.
    expect("ABC12OV", error_kind::structure);
}

void test_covers_worked_cases() {
    expect("ZZZ001", error_kind::length);
}

// ==== brasil-cartao-nacional-de-saude
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    if (auto e = check_digits(s, {15})) {
        return e;
    }
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if (!one_of(digit_value(s[0]), {1, 2, 7, 8, 9})) {
        return error_kind::structure;
    }
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    std::vector<long long> weights;
    for (long long w = 15; w >= 1; --w) {
        weights.push_back(w);
    }
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    if (weighted_sum(digits_of(s), weights) % 11 == 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_the_weighted_sum() {
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    expect("700000000000006", error_kind::checksum);
    // A leading 3 is not a card type that is issued.
    expect("300000000000005", error_kind::structure);
}

void test_covers_worked_cases() {
    expect("70000000000000", error_kind::length);
}

// ==== cesko-cestovni-pas
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return check_digits(s, {8, 9});
}
// TESTS
void test_covers_worked_cases() {
    expect("1234567", error_kind::length);
}

// ==== kypros-national-passport-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    bool ok = false;
    if (s[0] == 'E') {
        ok = s.size() == 7;
    } else if (s[0] == 'K') {
        ok = s.size() == 9;
    } else {
        return error_kind::structure;
    }
    // A known series letter with the other series' length (or any other length) is Length.
    if (!ok) {
        return error_kind::length;
    }
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    if (is_digits(s.substr(1))) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_accepts_both_generations() {
    // An older E-series passport number of seven characters.
    expect("E123456", std::nullopt);
    // An E-series number with the K-series length is rejected on length.
    expect("E12345678", error_kind::length);
    // X is not a passport series letter.
    expect("X1234567", error_kind::structure);
}

// ==== ellada-dematerialised-securities-system
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: ten digits. No check digit is applied because none is published.
    return check_digits(s, {10});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456789", error_kind::length);
}

// ==== espana-tarjeta-sanitaria-individual
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (s.size() >= 8 && s.size() <= 16) {
        return std::nullopt;
    }
    return error_kind::length;
}
// TESTS
void test_covers_worked_cases() {
    expect("00000000000000000000", error_kind::length);
}

// ==== eire-individual-health-identifier
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return check_digits(s, {10});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456789", error_kind::length);
}

// ==== liechtenstein-national-identity-card-number
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits: a
/// non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
/// and letters and digits in the wrong places are Structure.
inline std::optional<error_kind> letters_then_digits(std::string_view s, std::size_t letters, std::size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The total length is fixed by the layout.
    if (s.size() != letters + digits) {
        return error_kind::length;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s.substr(0, letters)) && is_digits(s.substr(letters))) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (!letters_then_digits(s, 2, 8)) {
        return std::nullopt;
    }
    return letters_then_digits(s, 2, 9);
}
// TESTS
void test_covers_worked_cases() {
    expect("ID0221435860", error_kind::length);
    expect("0D022143586", error_kind::structure);
}

// ==== liechtenstein-passport-number
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits: a
/// non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
/// and letters and digits in the wrong places are Structure.
inline std::optional<error_kind> letters_then_digits(std::string_view s, std::size_t letters, std::size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The total length is fixed by the layout.
    if (s.size() != letters + digits) {
        return error_kind::length;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s.substr(0, letters)) && is_digits(s.substr(letters))) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, 1, 5);
}
// TESTS
void test_covers_worked_cases() {
    expect("R0053", error_kind::length);
    expect("000536", error_kind::structure);
}

// ==== portugal-passaporte
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits: a
/// non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
/// and letters and digits in the wrong places are Structure.
inline std::optional<error_kind> letters_then_digits(std::string_view s, std::size_t letters, std::size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The total length is fixed by the layout.
    if (s.size() != letters + digits) {
        return error_kind::length;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s.substr(0, letters)) && is_digits(s.substr(letters))) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, 1, 6);
}
// TESTS
void test_covers_worked_cases() {
    expect("C12345", error_kind::length);
    expect("0123456", error_kind::structure);
}

// ==== romania-pasaport
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits: a
/// non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
/// and letters and digits in the wrong places are Structure.
inline std::optional<error_kind> letters_then_digits(std::string_view s, std::size_t letters, std::size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The total length is fixed by the layout.
    if (s.size() != letters + digits) {
        return error_kind::length;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s.substr(0, letters)) && is_digits(s.substr(letters))) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, 2, 6);
}
// TESTS
void test_covers_worked_cases() {
    expect("AB12345", error_kind::length);
    expect("0B123456", error_kind::structure);
}

// ==== slovensko-pas
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits: a
/// non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
/// and letters and digits in the wrong places are Structure.
inline std::optional<error_kind> letters_then_digits(std::string_view s, std::size_t letters, std::size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The total length is fixed by the layout.
    if (s.size() != letters + digits) {
        return error_kind::length;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s.substr(0, letters)) && is_digits(s.substr(letters))) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, 2, 7);
}
// TESTS
void test_covers_worked_cases() {
    expect("AB123456", error_kind::length);
    expect("0B1234567", error_kind::structure);
}

// ==== lietuva-pasas
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: eight digits. No check digit is applied because none is published.
    return check_digits(s, {8});
}
// TESTS
void test_covers_worked_cases() {
    expect("1234567", error_kind::length);
}

// ==== malta-national-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Seven digits plus one suffix letter make eight characters.
    if (s.size() != 8) {
        return error_kind::length;
    }
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    const bool suffix = one_of_str(s.substr(7, 1), {"A", "B", "G", "H", "L", "M", "P", "Z"});
    if (is_digits(s.substr(0, 7)) && suffix) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("0123456", error_kind::length);
    expect("A123456M", error_kind::structure);
}

// ==== malta-passport-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: seven digits. No check digit is applied because none is published.
    return check_digits(s, {7});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456", error_kind::length);
}

// ==== nederland-paspoort-nummer
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
/// Characters or Length), two letters first, a digit last, and no letter O anywhere (else
/// Structure). No check digit is published, so none is applied.
inline std::optional<error_kind> dutch_document_number(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The document number is always nine characters.
    if (s.size() != 9) {
        return error_kind::length;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const bool has_o = s.find('O') != std::string_view::npos;
    const bool shape = is_upper(s.substr(0, 2)) && is_ascii_digit(s[8]) && !has_o;
    // Any deviation from that layout is a Structure error.
    if (shape) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Dutch passports and identity cards share one document-number layout.
    return dutch_document_number(s);
}
// TESTS
void test_rejects_the_letter_o() {
    // The letter O is never used in a document number.
    expect("SPOCI2014", error_kind::structure);
    // The second character must be a letter, not a digit.
    expect("S1ECI2014", error_kind::structure);
    // The last character must be a digit.
    expect("SPECI201X", error_kind::structure);
}

void test_covers_worked_cases() {
    expect("SPECI201", error_kind::length);
}

// ==== nederland-identiteitskaart-nummer
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
/// Characters or Length), two letters first, a digit last, and no letter O anywhere (else
/// Structure). No check digit is published, so none is applied.
inline std::optional<error_kind> dutch_document_number(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The document number is always nine characters.
    if (s.size() != 9) {
        return error_kind::length;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const bool has_o = s.find('O') != std::string_view::npos;
    const bool shape = is_upper(s.substr(0, 2)) && is_ascii_digit(s[8]) && !has_o;
    // Any deviation from that layout is a Structure error.
    if (shape) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Identity cards use the same document-number layout as Dutch passports.
    return dutch_document_number(s);
}
// TESTS
void test_covers_worked_cases() {
    expect("IZR12345", error_kind::length);
    expect("0ZR123456", error_kind::structure);
}

// ==== pilipinas-philhealth-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return check_digits(s, {12});
}
// TESTS
void test_covers_worked_cases() {
    expect("12345678901", error_kind::length);
}

// ==== hanguk-jumin-deungnok-beonho
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters), thirteen of them (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    long long century = 2000;
    if (s[6] == '9' || s[6] == '0') {
        century = 1800;
    } else if (s[6] == '1' || s[6] == '2' || s[6] == '5' || s[6] == '6') {
        century = 1900;
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (is_calendar_date(century + field(s.substr(0, 2)), field(s.substr(2, 2)), field(s.substr(4, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_uses_the_century_digit() {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", std::nullopt);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", error_kind::date);
}

void test_covers_worked_cases() {
    expect("800101123456", error_kind::length);
}

// ==== misr-al-raqm-al-qawmi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters), fourteen of them (else Length).
    if (auto e = check_digits(s, {14})) {
        return e;
    }
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    long long century = 0;
    if (s[0] == '2') {
        century = 1900;
    } else if (s[0] == '3') {
        century = 2000;
    } else {
        return error_kind::structure;
    }
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if (!is_calendar_date(century + field(s.substr(1, 2)), field(s.substr(3, 2)), field(s.substr(5, 2)))) {
        return error_kind::date;
    }
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    if (one_of(field(s.substr(7, 2)), {1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27,
                                       28, 29, 31, 32, 33, 34, 35, 88})) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_checks_century_date_and_governorate() {
    // Century digit 1 is not issued.
    expect("19001011234567", error_kind::structure);
    // 30 February 1990 is not a real date.
    expect("29002301234567", error_kind::date);
    // Governorate 99 does not exist.
    expect("29001019934567", error_kind::structure);
}

void test_covers_worked_cases() {
    expect("2900101123456", error_kind::length);
}

// ==== viet-nam-can-cuoc-cong-dan
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return check_digits(s, {12});
}
// TESTS
void test_covers_worked_cases() {
    expect("00108012345", error_kind::length);
}

// ==== pakistan-computerized-national-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters), thirteen of them (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (s[0] >= '1' && s[0] <= '7') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("352021234567", error_kind::length);
    expect("0520212345671", error_kind::structure);
}

// ==== colombia-cedula-de-ciudadania
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return check_digits(s, {6, 7, 8, 9, 10});
}
// TESTS
void test_covers_worked_cases() {
    expect("10203040500", error_kind::length);
}

// ==== nigeria-national-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: eleven digits. No check digit is applied because none is published.
    return check_digits(s, {11});
}
// TESTS
void test_covers_worked_cases() {
    expect("1234567890", error_kind::length);
}

// ==== peru-documento-nacional-de-identidad
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (s.size() != 8 && s.size() != 9) {
        return error_kind::length;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!is_digits(s.substr(0, 8))) {
        return error_kind::characters;
    }
    // Without the optional check character there is nothing more to verify.
    if (s.size() == 8) {
        return std::nullopt;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    const auto r = static_cast<std::size_t>(weighted_sum(digits_of(s.substr(0, 8)), {3, 2, 7, 6, 5, 4, 3, 2}) % 11);
    const char check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if (std::string_view("65432110987")[r] == check || std::string_view("KJIHGFEDCBA")[r] == check) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_accepts_with_or_without_the_check_character() {
    // The bare eight-digit number has no check to fail.
    expect("10117410", std::nullopt);
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", std::nullopt);
    // A wrong check digit is rejected.
    expect("10117410-3", error_kind::checksum);
}

void test_covers_worked_cases() {
    expect("1011741020", error_kind::length);
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    return check_digits(s, {11});
}
// PUBLIC
/// @brief True when the cédula, separators ignored, passes the Luhn check.
///
/// A failure is a warning, not a rejection: a few early numbers fail it and are still valid,
/// so validate() checks only the characters and the length.
///
/// @code
/// luhn_check_passes("001-1391820-5");  // true
/// @endcode
///
/// @param value the cédula as typed or stored, with or without separators
/// @return whether the digits pass the Luhn check
[[nodiscard]] inline bool luhn_check_passes(std::string_view value) {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return detail::luhn_valid(detail::compact_unchecked(value));
}
// TESTS
void test_luhn_is_advisory() {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", std::nullopt);
    // The advisory check reports the Luhn failure.
    CHECK(!luhn_check_passes("001-1391820-4"));
    // The documented example passes.
    CHECK(luhn_check_passes("001-1391820-5"));
}

void test_covers_worked_cases() {
    expect("0011391820", error_kind::length);
}

// ==== costa-rica-cedula-de-identidad
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    if (auto e = check_digits(s, {9, 10})) {
        return e;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    if (s.size() == 10) {
        if (s[0] != '0') {
            return error_kind::structure;
        }
        s = s.substr(1);
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if (s[0] == '0') {
        return error_kind::structure;
    }
    return std::nullopt;
}

/// True when the code point is in the Unicode White_Space set, which is what Rust's str trim
/// removes.
inline bool is_rust_white_space(std::uint32_t c) noexcept {
    return (c >= 0x09 && c <= 0x0D) || c == 0x20 || c == 0x85 || c == 0xA0 || c == 0x1680
        || (c >= 0x2000 && c <= 0x200A) || c == 0x2028 || c == 0x2029 || c == 0x202F || c == 0x205F
        || c == 0x3000;
}

/// The code point of the UTF-8 character that starts at byte `i` and its length in bytes. A
/// byte that does not start a well-formed character counts as one character that is not white
/// space (input from Rust is always UTF-8, so this only keeps other input safe).
inline std::pair<std::uint32_t, std::size_t> decode_at(std::string_view s, std::size_t i) noexcept {
    const auto b = static_cast<unsigned char>(s[i]);
    std::size_t n = 0;
    std::uint32_t c = 0;
    if (b < 0x80) {
        return {b, 1};
    } else if ((b & 0xE0) == 0xC0) {
        n = 2;
        c = b & 0x1Fu;
    } else if ((b & 0xF0) == 0xE0) {
        n = 3;
        c = b & 0x0Fu;
    } else if ((b & 0xF8) == 0xF0) {
        n = 4;
        c = b & 0x07u;
    } else {
        return {0xFFFD, 1};
    }
    if (i + n > s.size()) {
        return {0xFFFD, 1};
    }
    for (std::size_t k = 1; k < n; ++k) {
        const auto next = static_cast<unsigned char>(s[i + k]);
        if ((next & 0xC0) != 0x80) {
            return {0xFFFD, 1};
        }
        c = (c << 6) | (next & 0x3Fu);
    }
    if ((n == 2 && c < 0x80) || (n == 3 && (c < 0x800 || (c >= 0xD800 && c <= 0xDFFF)))
        || (n == 4 && (c < 0x10000 || c > 0x10FFFF))) {
        return {0xFFFD, 1};
    }
    return {c, n};
}

/// The value with leading and trailing Unicode white space removed, as Rust's str trim.
inline std::string_view rust_trim(std::string_view value) noexcept {
    // Walk forwards over the characters; start is the first byte of the first non-space
    // character and end is just past the last one.
    std::size_t start = value.size();
    std::size_t end = 0;
    for (std::size_t i = 0; i < value.size();) {
        const auto [c, n] = decode_at(value, i);
        if (!is_rust_white_space(c)) {
            if (start == value.size()) {
                start = i;
            }
            end = i + n;
        }
        i += n;
    }
    return start < end ? value.substr(start, end - start) : std::string_view();
}

inline std::string compact_unchecked(std::string_view value) {
    // Trim white space as Rust's str trim does (the Unicode White_Space set), then split the
    // written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    const std::string_view trimmed = rust_trim(value);
    std::vector<std::string_view> parts;
    std::size_t from = 0;
    for (std::size_t i = 0; i < trimmed.size(); ++i) {
        if (trimmed[i] == '-') {
            parts.push_back(trimmed.substr(from, i - from));
            from = i + 1;
        }
    }
    parts.push_back(trimmed.substr(from));
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts.size() == 3 && is_digits(parts[0]) && is_digits(parts[1]) && is_digits(parts[2]) && parts[0].size() == 1
        && parts[1].size() <= 4 && parts[2].size() <= 4) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        std::string out(parts[0]);
        out.append(4 - parts[1].size(), '0').append(parts[1]);
        out.append(4 - parts[2].size(), '0').append(parts[2]);
        return out;
    }
    // Any other written form: just remove separators and let validate_compact judge it.
    return strip_separators(value);
}
// TESTS
void test_reads_the_dashed_form() {
    // The dashed form with short parts is zero-padded to nine digits.
    CHECK(compact("1-613-584") == "106130584");
    // That padded form is then accepted.
    expect("1-613-584", std::nullopt);
    // The ten-digit form with a leading zero is accepted.
    expect("0106130584", std::nullopt);
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", error_kind::structure);
    // Overlong UTF-8 sequences and ASCII controls are not White_Space and are rejected.
    expect("\xc0\xa0" "1-613-584", error_kind::characters);
    expect("\xe0\x80\xa0" "1-613-584", error_kind::characters);
    expect("\xf0\x80\x80\xa0" "1-613-584", error_kind::characters);
    expect("\x1c" "1-613-584", error_kind::characters);
}

void test_covers_worked_cases() {
    expect("10613058", error_kind::length);
}

// ==== guatemala-codigo-unico-de-identificacion
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    static constexpr long long municipalities[22] = {17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9,
                                                     30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17};
    // Digits only (else Characters), thirteen of them (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    const long long department = field(s.substr(9, 2));
    const long long municipality = field(s.substr(11, 2));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > 22) {
        return error_kind::structure;
    }
    const long long count = municipalities[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    if (municipality >= 1 && municipality <= count) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_checks_department_and_municipality() {
    // Department 23 does not exist.
    expect("2643138602301", error_kind::structure);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", error_kind::structure);
    // Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", std::nullopt);
}

void test_covers_worked_cases() {
    expect("264313860010", error_kind::length);
}

// ==== mauritius-national-identity-card-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
    // Only the first 17 entries (0-9, A-G) can appear as a check character.
    static constexpr std::string_view alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if (s.size() != 14) {
        return error_kind::length;
    }
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if (!is_ascii_upper(s[0]) || !is_digits(s.substr(1, 12))) {
        return error_kind::structure;
    }
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if (!is_month_day(field(s.substr(3, 2)), field(s.substr(1, 2)))) {
        return error_kind::date;
    }
    // Value of a character: its index in the alphabet (always found, since s is upper alnum).
    const auto value = [](char c) -> long long {
        const std::size_t i = alphabet.find(c);
        return i == std::string_view::npos ? 0 : static_cast<long long>(i);
    };
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    long long sum = 0;
    for (std::size_t i = 0; i < 13; ++i) {
        sum += value(s[i]) * static_cast<long long>(14 - i);
    }
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    const auto index = static_cast<std::size_t>((17 - sum % 17) % 17);
    // The last character (position 13) must be the alphabet entry at index, else a Checksum
    // error.
    if (alphabet[index] == s[13]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_date_and_check_character() {
    // A wrong check character is rejected.
    expect("J0101801234566", error_kind::checksum);
    // Day 32 is not a real day of the month.
    expect("J3201801234565", error_kind::date);
}

void test_covers_worked_cases() {
    expect("J010180123456", error_kind::length);
    expect("00101801234565", error_kind::structure);
}

// ==== ghana-card-personal-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if (s.size() < 12 || s.size() > 14) {
        return error_kind::length;
    }
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    if (is_upper(s.substr(0, 3)) && is_digits(s.substr(3, s.size() - 4))) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("00000000000000000000", error_kind::length);
    expect("0HA1234567891", error_kind::structure);
}

// ==== ityopya-fayda-identification-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return check_digits(s, {12});
}
// TESTS
void test_covers_worked_cases() {
    expect("12345678901", error_kind::length);
}

// ==== bangladesh-national-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    return check_digits(s, {10, 13, 17});
}
// TESTS
void test_covers_worked_cases() {
    expect("123456789", error_kind::length);
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters), fourteen of them (else Length).
    if (auto e = check_digits(s, {14})) {
        return e;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (s[0] >= '1' && s[0] <= '6') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("3123456789012", error_kind::length);
    expect("01234567890123", error_kind::structure);
}

// ==== sri-lanka-national-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    long long day = 0;
    if (s.size() == 10 && is_digits(s.substr(0, 9)) && (s[9] == 'V' || s[9] == 'X')) {
        day = field(s.substr(2, 3));
    } else if (s.size() == 12 && is_digits(s)) {
        day = field(s.substr(4, 3));
    } else if (s.size() == 10 || s.size() == 12) {
        return error_kind::structure;
    } else {
        return error_kind::length;
    }
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    if ((day >= 1 && day <= 366) || (day >= 501 && day <= 866)) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_accepts_both_forms() {
    // The twelve-digit form issued since 2016.
    expect("197419202757", std::nullopt);
    // Day 399 falls between the male and female ranges.
    expect("743992757V", error_kind::date);
    // The old form must end in V or X.
    expect("742192757Q", error_kind::structure);
}

void test_covers_worked_cases() {
    expect("742192757", error_kind::length);
}
