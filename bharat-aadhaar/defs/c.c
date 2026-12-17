// ==== bharat-aadhaar
static E validate_compact(const char *s, size_t n) {
    // An Aadhaar number is always twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s[0] == '0' || s[0] == '1') {
        return E_STRUCTURE;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeff_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_rejects_a_leading_one_and_a_wrong_check(void) {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", E_STRUCTURE);
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", E_CHECKSUM);
}
