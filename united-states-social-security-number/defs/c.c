// ==== united-states-social-security-number
static E validate_compact(const char *s, size_t n) {
    // An SSN is nine digits.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 1-3 are the area number.
    uint32_t area = field(s, 3);
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || equals(s + 3, 2, "00") || equals(s + 5, n - 5, "0000")) {
        return E_STRUCTURE;
    }
    return E_OK;
}
// TESTS
static void test_checks_excluded_area_group_and_serial(void) {
    expect("123-45-6789", E_OK);
    expect("000-45-6789", E_STRUCTURE);
    expect("666-45-6789", E_STRUCTURE);
    expect("900-45-6789", E_STRUCTURE);
    expect("123-00-6789", E_STRUCTURE);
    expect("123-45-0000", E_STRUCTURE);
}
