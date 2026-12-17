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
