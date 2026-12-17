// ==== turkiye-tc-kimlik-numarasi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly eleven (else Length).
    if (auto e = check_digits(s, {11})) {
        return e;
    }
    // Numbers are never issued with a leading zero (Structure).
    if (s[0] == '0') {
        return error_kind::structure;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    const auto d = digits_of(s);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    const long long odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    const long long even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if (((odd * 7 - even) % 10 + 10) % 10 != d[9]) {
        return error_kind::checksum;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    long long sum = 0;
    for (std::size_t i = 0; i < 10; ++i) {
        sum += d[i];
    }
    if (sum % 10 == d[10]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("00000000146", error_kind::structure);
    expect("20000000146", error_kind::checksum);
}
