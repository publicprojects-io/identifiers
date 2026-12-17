// ==== schweiz-ahv-nummer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!starts_with(s, "756")) {
        return error_kind::structure;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    const auto d = digits_of(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    long long sum = 0;
    for (std::size_t i = 0; i < 12; ++i) {
        sum += d[i] * (i % 2 == 0 ? 1 : 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    if ((10 - sum % 10) % 10 == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_country_prefix_and_ean13() {
    expect("756.9217.0706.00", std::nullopt);
    expect("755.9217.0769.85", error_kind::structure);
    expect("756.9217.0769.84", error_kind::checksum);
}
