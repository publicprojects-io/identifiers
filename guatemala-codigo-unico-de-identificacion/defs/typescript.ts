// ==== guatemala-codigo-unico-de-identificacion
function validateCompact(s: string): ErrorKind | null {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    const MUNICIPALITIES = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    const department = field(s.slice(9, 11));
    const municipality = field(s.slice(11, 13));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    const count = department >= 1 ? MUNICIPALITIES[department - 1] : undefined;
    if (count === undefined) return "Structure";
    // The municipality must be 01 up to that department's count, else Structure.
    return municipality >= 1 && municipality <= count ? null : "Structure";
}
// TESTS
test("checks department and municipality", () => {
    // Department 23 does not exist.
    expect(validate("2643138602301")).toEqual({ valid: false, error: "Structure" });
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect(validate("2643138600118")).toEqual({ valid: false, error: "Structure" });
    // Municipality 17, the last one in department 01, is accepted.
    expect(validate("2643138600117")).toEqual({ valid: true });
});

test("covers worked cases", () => {
    expect(validate("264313860010")).toEqual({ valid: false, error: "Length" });
});
