// ==== australia-individual-healthcare-identifier
static E validate_compact(const char *s, size_t n) {
    // An IHI is sixteen digits, in the same format as a card number.
    E r = check_digits(s, n, (const size_t[]){16}, 1);
    if (r != E_OK) {
        return r;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!starts_with(s, n, "800360")) {
        return E_STRUCTURE;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhn_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("800360876543210", E_LENGTH);
    expect("0003608765432109", E_STRUCTURE);
    expect("8003600765432109", E_CHECKSUM);
}
