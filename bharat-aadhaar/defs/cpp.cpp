// ==== bharat-aadhaar
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An Aadhaar number is always twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s[0] == '0' || s[0] == '1') {
        return error_kind::structure;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    if (verhoeff_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_rejects_a_leading_one_and_a_wrong_check() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", error_kind::structure);
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", error_kind::checksum);
}
