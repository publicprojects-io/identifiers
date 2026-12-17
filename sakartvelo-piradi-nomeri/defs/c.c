// ==== sakartvelo-piradi-nomeri
static E validate_compact(const char *s, size_t n) {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return check_digits(s, n, (const size_t[]){11}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0100101234", E_LENGTH);
}
