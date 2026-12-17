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
