// ==== nederland-paspoort-nummer
/* Checks the Dutch travel-document number layout: nine digits or upper-case letters
 * (else Characters or Length), two letters first, a digit last, and no letter O anywhere
 * (else Structure). No check digit is published, so none is applied. */
static E dutch_document_number(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The document number is always nine characters.
    if (n != 9) {
        return E_LENGTH;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    bool shape = is_upper(s, 2) && is_digit(s[8]);
    for (size_t i = 0; i < n; i++) {
        if (s[i] == 'O') {
            shape = false;
        }
    }
    // Any deviation from that layout is a Structure error.
    if (shape) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Dutch passports and identity cards share one document-number layout.
    return dutch_document_number(s, n);
}
// TESTS
static void test_rejects_the_letter_o(void) {
    // The letter O is never used in a document number.
    expect("SPOCI2014", E_STRUCTURE);
    // The second character must be a letter, not a digit.
    expect("S1ECI2014", E_STRUCTURE);
    // The last character must be a digit.
    expect("SPECI201X", E_STRUCTURE);
}

static void test_covers_worked_cases(void) {
    expect("SPECI201", E_LENGTH);
}
