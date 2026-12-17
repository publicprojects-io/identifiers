// ==== argentina-codigo-unico-de-identificacion-laboral
static E validate_compact(const char *s, size_t n) {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!(equals(s, 2, "20") || equals(s, 2, "23") || equals(s, 2, "24") || equals(s, 2, "27")
          || equals(s, 2, "30") || equals(s, 2, "33") || equals(s, 2, "34"))) {
        return E_STRUCTURE;
    }
    uint32_t d[11];
    digits_of(s, n, d);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    uint32_t check = 11 - weighted_sum(d, 11, (const uint32_t[]){5, 4, 3, 2, 7, 6, 5, 4, 3, 2}, 10) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("2012345678", E_LENGTH);
    expect("00123456786", E_STRUCTURE);
    expect("30123456786", E_CHECKSUM);
}
