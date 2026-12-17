// ==== schweiz-ahv-nummer
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!starts_with(s, n, "756")) {
        return E_STRUCTURE;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    uint32_t d[13];
    digits_of(s, n, d);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    uint32_t sum = 0;
    for (size_t i = 0; i < 12; i++) {
        sum += d[i] * (i % 2 == 0 ? 1u : 3u);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - sum % 10) % 10 == d[12] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_country_prefix_and_ean13(void) {
    expect("756.9217.0706.00", E_OK);
    expect("755.9217.0769.85", E_STRUCTURE);
    expect("756.9217.0769.84", E_CHECKSUM);
}
