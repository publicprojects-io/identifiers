// ==== guatemala-codigo-unico-de-identificacion
static E validate_compact(const char *s, size_t n) {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    static const uint32_t MUNICIPALITIES[22] = {17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17};
    // Digits only (else Characters), thirteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    uint32_t department = field(s + 9, 2);
    uint32_t municipality = field(s + 11, 2);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > 22) {
        return E_STRUCTURE;
    }
    uint32_t count = MUNICIPALITIES[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    if (municipality >= 1 && municipality <= count) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_checks_department_and_municipality(void) {
    // Department 23 does not exist.
    expect("2643138602301", E_STRUCTURE);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", E_STRUCTURE);
    // Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", E_OK);
}

static void test_covers_worked_cases(void) {
    expect("264313860010", E_LENGTH);
}
