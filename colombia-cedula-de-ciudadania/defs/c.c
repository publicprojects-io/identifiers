// ==== colombia-cedula-de-ciudadania
static E validate_compact(const char *s, size_t n) {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return check_digits(s, n, (const size_t[]){6, 7, 8, 9, 10}, 5);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("10203040500", E_LENGTH);
}
