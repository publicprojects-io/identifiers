// ==== al-kuwayt-al-raqm-al-madani
function validateCompact(s) {
    // A Civil ID number is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    const d = digitsOf(s);
    const d0 = d[0] ?? 0;
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d0 < 2 || d0 > 3) return "Structure";
    // Map 2 to 1900 and 3 to 2000.
    const century = 1700 + d0 * 100;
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
    assert.deepEqual(validate("29001150123"), { valid: false, error: "Length" });
    assert.deepEqual(validate("190011501239"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("290013501239"), { valid: false, error: "Date" });
    assert.deepEqual(validate("290011501238"), { valid: false, error: "Checksum" });
    assert.deepEqual(validate("290011501247"), { valid: true });
    assert.deepEqual(validate("000000000027"), { valid: false, error: "Structure" });
});
