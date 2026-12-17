// ==== latvija-personas-kods
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (s.startsWith("32")) return null;
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    const d = digitsOf(s);
    const centuryDigit = d[6] ?? 0;
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (centuryDigit > 2) return "Structure";
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    const century = 1800 + centuryDigit * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s.slice(4, 6)), field(s.slice(2, 4)), field(s.slice(0, 2)))) {
        return "Date";
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; it is subtracted next.
    const sum = weightedSum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2]);
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the Euclidean remainder
    // is just safe.
    const check = ((((1101 - sum) % 11) + 11) % 11) % 10;
    // The eleventh digit must match; otherwise Checksum.
    return check === d[10] ? null : "Checksum";
}
// TESTS
test("checks modern prefix and legacy century", () => {
    expect(validate("32009999999")).toEqual({ valid: true });
    expect(validate("290200-20017")).toEqual({ valid: true });
    expect(validate("290200-00017")).toEqual({ valid: false, error: "Date" });
    expect(validate("161175-39997")).toEqual({ valid: false, error: "Structure" });
    expect(validate("161175-19998")).toEqual({ valid: false, error: "Checksum" });
});
