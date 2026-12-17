// ==== nederland-paspoort-nummer
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
/// Characters or Length), two letters first, a digit last, and no letter O anywhere (else
/// Structure). No check digit is published, so none is applied.
inline std::optional<error_kind> dutch_document_number(std::string_view s) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // The document number is always nine characters.
    if (s.size() != 9) {
        return error_kind::length;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const bool has_o = s.find('O') != std::string_view::npos;
    const bool shape = is_upper(s.substr(0, 2)) && is_ascii_digit(s[8]) && !has_o;
    // Any deviation from that layout is a Structure error.
    if (shape) {
        return std::nullopt;
    }
    return error_kind::structure;
}

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Dutch passports and identity cards share one document-number layout.
    return dutch_document_number(s);
}
// TESTS
void test_rejects_the_letter_o() {
    // The letter O is never used in a document number.
    expect("SPOCI2014", error_kind::structure);
    // The second character must be a letter, not a digit.
    expect("S1ECI2014", error_kind::structure);
    // The last character must be a digit.
    expect("SPECI201X", error_kind::structure);
}

void test_covers_worked_cases() {
    expect("SPECI201", error_kind::length);
}
