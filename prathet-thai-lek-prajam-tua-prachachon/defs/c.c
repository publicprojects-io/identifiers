// ==== prathet-thai-lek-prajam-tua-prachachon
static E validate_compact(const char *s, size_t n) {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[13];
    digits_of(s, n, d);
    // The first twelve digits are weighted 13 down to 2 from the left.
    uint32_t sum = weighted_sum(d, 13, (const uint32_t[]){13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2}, 12);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - sum % 11) % 10 == d[12] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0101700203514", E_CHECKSUM);
}
