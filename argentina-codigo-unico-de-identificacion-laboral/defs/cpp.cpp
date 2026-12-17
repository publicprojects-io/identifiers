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
