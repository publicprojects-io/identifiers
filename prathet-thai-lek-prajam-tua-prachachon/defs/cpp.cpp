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
