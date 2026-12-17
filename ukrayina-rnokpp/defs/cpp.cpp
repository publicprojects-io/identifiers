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
