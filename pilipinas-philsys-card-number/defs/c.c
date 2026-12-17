// ==== pilipinas-philsys-card-number
static E validate_compact(const char *s, size_t n) {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){16}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123456789012", E_LENGTH);
}
