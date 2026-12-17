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
