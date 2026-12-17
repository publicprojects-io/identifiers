// ==== luxembourg-matricule
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!isCalendarDate(field(s.slice(0, 4)), field(s.slice(4, 6)), field(s.slice(6, 8)))) {
        return "Date";
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    const luhn = luhnValid(s.slice(0, 12));
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    const verhoeff = verhoeffValid(s.slice(0, 11) + s.slice(12));
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? null : "Checksum";
}
// TESTS
test("rejects each check digit", () => {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    expect(validate("1893120105742")).toEqual({ valid: false, error: "Checksum" });
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect(validate("1893120105733")).toEqual({ valid: false, error: "Checksum" });
    // Month 13 does not exist, so the date rule fires before either check digit.
    expect(validate("1893130105732")).toEqual({ valid: false, error: "Date" });
});

test("covers worked cases", () => {
    expect(validate("189312010573")).toEqual({ valid: false, error: "Length" });
});
