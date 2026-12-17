// ==== qazaqstan-zheke-saikestendiru-nomiri
function validateCompact(s: string): ErrorKind | null {
    // An IIN is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    const d = digitsOf(s);
    const centuryDigit = d[6] ?? 0;
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (centuryDigit < 1 || centuryDigit > 6) return "Structure";
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    const century = 1800 + Math.floor((centuryDigit - 1) / 2) * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!isCalendarDate(century + field(s.slice(0, 2)), field(s.slice(2, 4)), field(s.slice(4, 6)))) {
        return "Date";
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    let check = weightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check === 10) {
        check = weightedSum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check !== 10 && check === d[11] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("050101300016")).toEqual({ valid: false, error: "Checksum" });
});
