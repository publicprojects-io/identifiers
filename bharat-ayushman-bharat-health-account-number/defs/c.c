// ==== bharat-ayushman-bharat-health-account-number
static E validate_compact(const char *s, size_t n) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){14}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1234567890123", E_LENGTH);
}
