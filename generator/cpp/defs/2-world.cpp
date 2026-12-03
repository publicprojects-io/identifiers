// ==== canada-social-insurance-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_luhn_digit() {
    expect("046 454 286", std::nullopt);
    expect("046 454 287", error_kind::checksum);
}

// ==== australia-tax-file-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (weighted_sum(digits_of(s), {1, 4, 3, 7, 5, 8, 6, 9, 10}) % 11 == 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_nine_digit_weights() {
    expect("123 456 782", std::nullopt);
    expect("123 456 78", error_kind::length);
    expect("123 456 783", error_kind::checksum);
}

// ==== bharat-aadhaar
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An Aadhaar number is always twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s[0] == '0' || s[0] == '1') {
        return error_kind::structure;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    if (verhoeff_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_rejects_a_leading_one_and_a_wrong_check() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", error_kind::structure);
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", error_kind::checksum);
}

// ==== chile-rol-unico-nacional
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    bool shape = !s.empty();
    if (shape) {
        for (std::size_t i = 0; i + 1 < s.size(); ++i) {
            if (!is_ascii_digit(s[i])) {
                shape = false;
            }
        }
        const char last = s[s.size() - 1];
        if (!is_ascii_digit(last) && last != 'K') {
            shape = false;
        }
    }
    // Any other character (a lower-case k included) is reported as Characters.
    if (!shape) {
        return error_kind::characters;
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if (s.size() < 2 || s.size() > 9) {
        return error_kind::length;
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    const auto body = digits_of(s.substr(0, s.size() - 1));
    long long sum = 0;
    for (std::size_t i = 0; i < body.size(); ++i) {
        sum += body[body.size() - 1 - i] * static_cast<long long>(2 + i % 6);
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    const long long n = 11 - sum % 11;
    const char expected = n == 11 ? '0' : n == 10 ? 'K' : static_cast<char>('0' + n);
    // The computed character must equal the last character as given, else Checksum.
    if (expected == s[s.size() - 1]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_short_body_and_k_or_zero_check() {
    expect("1-9", std::nullopt);
    expect("100008-K", std::nullopt);
    expect("100002-0", std::nullopt);
    expect("100008-k", error_kind::characters);
    expect("12.345.678-0", error_kind::checksum);
}

// ==== uruguay-cedula-de-identidad
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    if (auto e = check_digits(s, {7, 8})) {
        return e;
    }
    // The body is everything but the last (check) digit.
    std::vector<long long> body = digits_of(s.substr(0, s.size() - 1));
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    while (body.size() < 7) {
        body.insert(body.begin(), 0);
    }
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    const long long check = (10 - weighted_sum(body, {2, 9, 8, 7, 6, 3, 4}) % 10) % 10;
    // Compare with the last digit as given; a mismatch is Checksum.
    if (check == number(s.substr(s.size() - 1))) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_six_and_seven_digit_bodies() {
    expect("1.234.567-2", std::nullopt);
    expect("123.456-1", std::nullopt);
    expect("123.456-2", error_kind::checksum);
}

// ==== ecuador-cedula-de-identidad
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A cédula is exactly ten digits.
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    const auto d = digits_of(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    const long long province = field(s.substr(0, 2));
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province == 30) || d[2] > 5) {
        return error_kind::structure;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    long long sum = 0;
    for (std::size_t i = 0; i < 9; ++i) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        long long product = d[i];
        if (i % 2 == 0) {
            product *= 2;
        }
        // Reduce a product of 10 to 18 to its digit sum.
        if (product > 9) {
            product -= 9;
        }
        sum += product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    if ((10 - sum % 10) % 10 == d[9]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_province_abroad_and_person_digit() {
    expect("1710034065", std::nullopt);
    expect("3010034068", std::nullopt);
    expect("2510034065", error_kind::structure);
    expect("1760034065", error_kind::structure);
    expect("1710034066", error_kind::checksum);
}

// ==== argentina-codigo-unico-de-identificacion-laboral
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!one_of_str(s.substr(0, 2), {"20", "23", "24", "27", "30", "33", "34"})) {
        return error_kind::structure;
    }
    const auto d = digits_of(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    long long check = 11 - weighted_sum(d, {5, 4, 3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    if (check != 10 && check == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("2012345678", error_kind::length);
    expect("00123456786", error_kind::structure);
    expect("30123456786", error_kind::checksum);
}

// ==== mexico-clave-unica-de-registro-de-poblacion
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters. Ñ is the two bytes C3 91 in UTF-8.
    if (s.empty()) {
        return error_kind::characters;
    }
    for (std::size_t i = 0; i < s.size(); ++i) {
        if (is_ascii_digit(s[i]) || is_ascii_upper(s[i])) {
            continue;
        }
        if (s.substr(i, 2) == "\303\221") {
            ++i;
            continue;
        }
        return error_kind::characters;
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (char_count(s) != 18) {
        return error_kind::length;
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if (s.size() != 18) {
        return error_kind::structure;
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    const bool shape = is_upper(s.substr(0, 4))
        && is_digits(s.substr(4, 6))
        && (s[10] == 'H' || s[10] == 'M' || s[10] == 'X')
        && is_upper(s.substr(11, 5))
        && is_upper_alnum(s.substr(16, 1))
        && is_ascii_digit(s[17]);
    // A character of the right kind in the wrong place is Structure.
    if (!shape) {
        return error_kind::structure;
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!is_month_day(field(s.substr(6, 2)), field(s.substr(8, 2)))) {
        return error_kind::date;
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    const auto value = [](char c) -> long long {
        if (is_ascii_digit(c)) {
            return c - '0';
        }
        if (c >= 'A' && c <= 'N') {
            return c - 'A' + 10;
        }
        return c - 'A' + 11;
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    long long sum = 0;
    for (std::size_t i = 0; i < 17; ++i) {
        sum += value(s[i]) * static_cast<long long>(18 - i);
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    if ((10 - sum % 10) % 10 == digit_value(s[17])) {
        return std::nullopt;
    }
    return error_kind::checksum;
}

inline std::string compact_unchecked(std::string_view value) {
    // A CURP has no separators to strip, so the value is used exactly as given.
    return std::string(value);
}
// TESTS
void test_covers_worked_cases() {
    expect("GODE561231HDFRRN0", error_kind::length);
    expect("0ODE561231HDFRRN00", error_kind::structure);
    expect("GODE560231HDFRRN00", error_kind::date);
    expect("AODE561231HDFRRN00", error_kind::checksum);
}

void test_checks_sex_letter_and_enye() {
    expect("GODE560229XDFRRN04", std::nullopt);
    expect("GODE561231\303\221DFRRN00", error_kind::structure);
    expect("GODE561231ZDFRRN00", error_kind::structure);
}

// ==== south-africa-identity-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A South African ID number is thirteen digits.
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!is_month_day(field(s.substr(2, 2)), field(s.substr(4, 2)))) {
        return error_kind::date;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] != '0' && s[10] != '1') {
        return error_kind::structure;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("8001015009287", error_kind::structure);
}

// ==== singapore-national-registration-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.size() != 9) {
        return error_kind::length;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!(s[0] == 'S' || s[0] == 'T' || s[0] == 'F' || s[0] == 'G') || !is_digits(s.substr(1, 7))
        || !is_ascii_upper(s[8])) {
        return error_kind::structure;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    const long long offset = s[0] == 'T' || s[0] == 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    const long long sum = weighted_sum(digits_of(s.substr(1, 7)), {2, 7, 6, 5, 4, 3, 2}) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const std::string_view table = s[0] == 'S' || s[0] == 'T' ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    if (table[static_cast<std::size_t>(sum % 11)] == s[8]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("S1234567", error_kind::length);
    expect("01234567D", error_kind::structure);
    expect("F1234567D", error_kind::checksum);
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // One letter and nine digits: ten characters.
    if (s.size() != 10) {
        return error_kind::length;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!is_ascii_upper(s[0]) || !(s[1] == '1' || s[1] == '2' || s[1] == '8' || s[1] == '9')
        || !is_digits(s.substr(1))) {
        return error_kind::structure;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const std::string_view letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    long long position = 0;
    for (std::size_t i = 0; i < letters.size(); ++i) {
        if (letters[i] == s[0]) {
            position = static_cast<long long>(i);
            break;
        }
    }
    const long long code = position + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    const auto d = digits_of(s.substr(1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const long long sum = code / 10 + code % 10 * 9 + weighted_sum(d, {8, 7, 6, 5, 4, 3, 2, 1}) + d[8];
    // The total must be a multiple of 10, else Checksum.
    if (sum % 10 == 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0123456789", error_kind::structure);
    expect("B123456789", error_kind::checksum);
}

// ==== nihon-kojin-bango
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An Individual Number (My Number) is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    const auto d = digits_of(s.substr(0, 11));
    static constexpr long long weights[11] = {2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6};
    long long sum = 0;
    for (std::size_t i = 0; i < 11; ++i) {
        sum += d[10 - i] * weights[i];
    }
    const long long remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    const long long check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    if (check == number(s.substr(11))) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_remainders_zero_and_one() {
    expect("1234 5678 9018", std::nullopt);
    expect("100000000080", std::nullopt);
    expect("100000000030", std::nullopt);
    expect("1234 5678 9019", error_kind::checksum);
}

// ==== zhongguo-jumin-shenfenzheng-haoma
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    bool shape = !s.empty();
    if (shape) {
        for (std::size_t i = 0; i + 1 < s.size(); ++i) {
            if (!is_ascii_digit(s[i])) {
                shape = false;
            }
        }
        const char last = s[s.size() - 1];
        if (!is_ascii_digit(last) && last != 'X') {
            shape = false;
        }
    }
    if (!shape) {
        return error_kind::characters;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.size() != 18) {
        return error_kind::length;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!is_calendar_date(field(s.substr(6, 4)), field(s.substr(10, 2)), field(s.substr(12, 2)))) {
        return error_kind::date;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    // The weighted sum modulo 11 selects the check character.
    const long long index =
        weighted_sum(digits_of(s.substr(0, 17)), {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    if (std::string_view("10X98765432")[static_cast<std::size_t>(index)] == s[17]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}

inline std::string compact_unchecked(std::string_view value) {
    // The number has no separators to strip, so the value is used exactly as given.
    return std::string(value);
}
// TESTS
void test_covers_worked_cases() {
    expect("01010519491231002X", error_kind::checksum);
}

void test_checks_check_x_and_leap_years() {
    expect("11010519491231002X", std::nullopt);
    expect("110105200002290021", std::nullopt);
    expect("11010519000229002X", error_kind::date);
    expect("11010519491231002x", error_kind::characters);
    expect("110105491231002", error_kind::length);
}

// ==== yisrael-teudat-zehut
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The full nine-digit form, including leading zeros, is required.
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    const auto d = digits_of(s);
    long long total = 0;
    for (std::size_t i = 0; i < d.size(); ++i) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        long long product = d[i];
        if (i % 2 == 1) {
            product *= 2;
        }
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        if (product > 9) {
            product -= 9;
        }
        total += product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    if (total % 10 == 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_nine_digits_and_luhn() {
    expect("000000018", std::nullopt);
    expect("18", error_kind::length);
    expect("000000019", error_kind::checksum);
}

// ==== iran-kod-e-melli
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A national code is ten digits (the first three identify the issuing office).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    bool same = true;
    for (char c : s) {
        if (c != s[0]) {
            same = false;
        }
    }
    if (same) {
        return error_kind::structure;
    }
    const auto d = digits_of(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    const long long remainder = weighted_sum(d, {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    const long long check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    if (check == d[9]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_repeated_digits_and_low_remainders() {
    expect("0499370899", std::nullopt);
    expect("0499370090", std::nullopt);
    expect("0499370041", std::nullopt);
    expect("1111111111", error_kind::structure);
    expect("0499370890", error_kind::checksum);
}

// ==== al-imarat-raqm-al-huwiyah
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    if (auto e = check_digits(s, {15})) {
        return e;
    }
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (s.substr(0, 3) != "784") {
        return error_kind::structure;
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("084198012345678", error_kind::structure);
    expect("784098012345678", error_kind::checksum);
}

// ==== hong-kong-identity-card
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The number of leading letters: one for most cards, two for some later series.
    std::size_t letters = 0;
    while (letters < s.size() && is_ascii_upper(s[letters])) {
        ++letters;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    const char last = s[s.size() - 1];
    const bool shape = letters >= 1 && letters <= 2
        && s.size() == letters + 7
        && is_digits(s.substr(letters, 6))
        && (is_ascii_digit(last) || last == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        if (s.size() >= 8 && s.size() <= 9) {
            return error_kind::structure;
        }
        return error_kind::length;
    }
    // Letter values: A is 10 through Z at 35.
    const auto letter = [](char c) -> long long { return c - 'A' + 10; };
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    std::vector<long long> values = {letters == 1 ? 36 : letter(s[0]), letter(s[letters - 1])};
    // Then the six digits, giving eight values in all.
    for (long long d : digits_of(s.substr(letters, 6))) {
        values.push_back(d);
    }
    // The eight values are weighted 9 down to 2 from the left.
    const long long sum = weighted_sum(values, {9, 8, 7, 6, 5, 4, 3, 2});
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    const long long n = 11 - sum % 11;
    const char expected = n == 11 ? '0' : n == 10 ? 'A' : static_cast<char>('0' + n);
    // The computed character must equal the last character, else Checksum.
    if (expected == last) {
        return std::nullopt;
    }
    return error_kind::checksum;
}

inline std::string compact_unchecked(std::string_view value) {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    const std::string stripped = strip_separators(value);
    std::string out;
    out.reserve(stripped.size());
    for (char c : stripped) {
        if (c != '(' && c != ')') {
            out.push_back(c);
        }
    }
    return out;
}
// TESTS
void test_checks_one_and_two_letter_prefixes() {
    expect("A123456(3)", std::nullopt);
    expect("AB123402(A)", std::nullopt);
    expect("A123404(0)", std::nullopt);
    expect("ABC12345(6)", error_kind::structure);
    expect("A123456(B)", error_kind::structure);
    expect("A123456(4)", error_kind::checksum);
}

// ==== prathet-thai-lek-prajam-tua-prachachon
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    const auto d = digits_of(s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    const long long sum = weighted_sum(d, {13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2});
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    if ((11 - sum % 11) % 10 == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0101700203514", error_kind::checksum);
}

// ==== australia-individual-healthcare-identifier
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An IHI is sixteen digits, in the same format as a card number.
    if (auto e = check_digits(s, {16})) {
        return e;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (s.substr(0, 6) != "800360") {
        return error_kind::structure;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("800360876543210", error_kind::length);
    expect("0003608765432109", error_kind::structure);
    expect("8003600765432109", error_kind::checksum);
}

// ==== united-states-social-security-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An SSN is nine digits.
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // Digits 1-3 are the area number.
    const long long area = field(s.substr(0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || s.substr(3, 2) == "00" || s.substr(5) == "0000") {
        return error_kind::structure;
    }
    return std::nullopt;
}
// TESTS
void test_checks_excluded_area_group_and_serial() {
    expect("123-45-6789", std::nullopt);
    expect("000-45-6789", error_kind::structure);
    expect("666-45-6789", error_kind::structure);
    expect("900-45-6789", error_kind::structure);
    expect("123-00-6789", error_kind::structure);
    expect("123-45-0000", error_kind::structure);
}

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

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Signed integers, because the first weight is negative (long long is already signed).
    const auto d = digits_of(s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (only nine weights are given).
    const long long sum = weighted_sum(d, {-1, 5, 7, 9, 4, 6, 10, 5, 7});
    // The Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    if (((sum % 11) + 11) % 11 % 10 == d[9]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("300632185", error_kind::length);
    expect("0006321856", error_kind::checksum);
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Both the national ID and the iqama are ten digits.
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if (s[0] != '1' && s[0] != '2') {
        return error_kind::structure;
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("0000000008", error_kind::structure);
    expect("2000000008", error_kind::checksum);
}

// ==== malaysia-kad-pengenalan
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A MyKad number is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    if (is_month_day(field(s.substr(2, 2)), field(s.substr(4, 2)))) {
        return std::nullopt;
    }
    return error_kind::date;
}
// TESTS
void test_checks_month_day_and_leap_day() {
    expect("800101-14-5678", std::nullopt);
    expect("990229-14-5678", std::nullopt);
    expect("800230-14-5678", error_kind::date);
}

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
