// ==== yisrael-teudat-zehut
static E validate_compact(const char *s, size_t n) {
    // The full nine-digit form, including leading zeros, is required.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    uint32_t d[9];
    digits_of(s, n, d);
    uint32_t total = 0;
    for (size_t i = 0; i < 9; i++) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        uint32_t product = d[i] * (i % 2 == 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_nine_digits_and_luhn(void) {
    expect("000000018", E_OK);
    expect("18", E_LENGTH);
    expect("000000019", E_CHECKSUM);
}
