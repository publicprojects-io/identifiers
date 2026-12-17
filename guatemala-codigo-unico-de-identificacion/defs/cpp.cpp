// ==== guatemala-codigo-unico-de-identificacion
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    static constexpr long long municipalities[22] = {17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9,
                                                     30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17};
    // Digits only (else Characters), thirteen of them (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    const long long department = field(s.substr(9, 2));
    const long long municipality = field(s.substr(11, 2));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > 22) {
        return error_kind::structure;
    }
    const long long count = municipalities[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    if (municipality >= 1 && municipality <= count) {
        return std::nullopt;
    }
    return error_kind::structure;
}
// TESTS
void test_checks_department_and_municipality() {
    // Department 23 does not exist.
    expect("2643138602301", error_kind::structure);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", error_kind::structure);
    // Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", std::nullopt);
}

void test_covers_worked_cases() {
    expect("264313860010", error_kind::length);
}
