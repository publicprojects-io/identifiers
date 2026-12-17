// ==== slovenija-emso
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    const d = digitsOf(s);
    // Positions 5-7 are the last three digits of the year of birth.
    const yyy = field(s.slice(4, 7));
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    const year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(year, field(s.slice(2, 4)), field(s.slice(0, 2)))) return "Date";
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    const n = 11 - (weightedSum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    const check = n === 11 ? 0 : n;
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return check !== 10 && check === d[12] ? null : "Checksum";
}
// TESTS
test("checks millennium year and unissued ten", () => {
    expect(validate("2902000500004")).toEqual({ valid: true });
    expect(validate("0101006500030")).toEqual({ valid: true });
    expect(validate("0101006500090")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("2902900500004")).toEqual({ valid: false, error: "Date" });
});
