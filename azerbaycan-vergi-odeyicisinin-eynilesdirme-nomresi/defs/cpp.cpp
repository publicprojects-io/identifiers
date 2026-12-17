// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A VOEN is ten digits.
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if (s[9] == '1' || s[9] == '2') {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_covers_worked_cases() {
    expect("140005742", error_kind::length);
    expect("1400057423", error_kind::structure);
    expect("1525855852", std::nullopt);
}
