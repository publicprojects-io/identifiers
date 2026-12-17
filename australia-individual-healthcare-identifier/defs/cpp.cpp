// ==== australia-individual-healthcare-identifier
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An IHI is sixteen digits, in the same format as a card number.
    if (auto e = check_digits(s, {16})) {
        return e;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (s.substr(0, 6) != "800360") {
        return error_kind::structure;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_covers_worked_cases() {
    expect("800360876543210", error_kind::length);
    expect("0003608765432109", error_kind::structure);
    expect("8003600765432109", error_kind::checksum);
}
