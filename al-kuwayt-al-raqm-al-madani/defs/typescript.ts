// ==== al-kuwayt-al-raqm-al-madani
function validateCompact(s: string): ErrorKind | null {
    // A Civil ID number is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    const d = digitsOf(s);
    const first = d[0] ?? 0;
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (first < 2 || first > 3) return "Structure";
    // Map 2 to 1900 and 3 to 2000.
    const century = 1700 + first * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s.slice(1, 3)), field(s.slice(3, 5)), field(s.slice(5, 7)))) {
        return "Date";
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    const check = 11 - (weightedSum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11);
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return check < 10 && check === d[11] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("29001150123")).toEqual({ valid: false, error: "Length" });
    expect(validate("190011501239")).toEqual({ valid: false, error: "Structure" });
    expect(validate("290013501239")).toEqual({ valid: false, error: "Date" });
    expect(validate("290011501238")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("290011501247")).toEqual({ valid: true });
    expect(validate("000000000027")).toEqual({ valid: false, error: "Structure" });
});
