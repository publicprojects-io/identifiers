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
