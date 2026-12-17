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
