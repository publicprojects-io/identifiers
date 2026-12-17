// ==== ellada-dematerialised-securities-system
static E validate_compact(const char *s, size_t n) {
    // Format only: ten digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){10}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123456789", E_LENGTH);
}
