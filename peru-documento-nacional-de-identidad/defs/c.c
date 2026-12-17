// ==== peru-documento-nacional-de-identidad
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (n != 8 && n != 9) {
        return E_LENGTH;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!is_digits(s, 8)) {
        return E_CHARACTERS;
    }
    // Without the optional check character there is nothing more to verify.
    if (n == 8) {
        return E_OK;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    uint32_t d[8];
    digits_of(s, 8, d);
    size_t r = (size_t)(weighted_sum(d, 8, (const uint32_t[]){3, 2, 7, 6, 5, 4, 3, 2}, 8) % 11);
    char check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if ("65432110987"[r] == check || "KJIHGFEDCBA"[r] == check) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_accepts_with_or_without_the_check_character(void) {
    // The bare eight-digit number has no check to fail.
    expect("10117410", E_OK);
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", E_OK);
    // A wrong check digit is rejected.
    expect("10117410-3", E_CHECKSUM);
}

static void test_covers_worked_cases(void) {
    expect("1011741020", E_LENGTH);
}
