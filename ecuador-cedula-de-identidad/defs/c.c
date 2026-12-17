// ==== ecuador-cedula-de-identidad
static E validate_compact(const char *s, size_t n) {
    // A cédula is exactly ten digits.
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[10];
    digits_of(s, n, d);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    uint32_t province = field(s, 2);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province == 30) || d[2] > 5) {
        return E_STRUCTURE;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    uint32_t sum = 0;
    for (size_t i = 0; i < 9; i++) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        uint32_t product = d[i] * (i % 2 == 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - sum % 10) % 10 == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_province_abroad_and_person_digit(void) {
    expect("1710034065", E_OK);
    expect("3010034068", E_OK);
    expect("2510034065", E_STRUCTURE);
    expect("1760034065", E_STRUCTURE);
    expect("1710034066", E_CHECKSUM);
}
