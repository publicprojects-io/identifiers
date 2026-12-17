// ==== senegal-carte-d-identite-biometrique-cedeao
function validateCompact(s: string): ErrorKind | null {
    // A card number is seventeen digits.
    const e = checkDigits(s, [17]);
    if (e) return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] === "1" || s[0] === "2")) return "Structure";
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    return isCalendarDate(field(s.slice(3, 7)), field(s.slice(7, 9)), field(s.slice(9, 11))) ? null : "Date";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1011980011512345")).toEqual({ valid: false, error: "Length" });
    expect(validate("30119800115123456")).toEqual({ valid: false, error: "Structure" });
    expect(validate("10119800230123456")).toEqual({ valid: false, error: "Date" });
    expect(validate("21420000229000011")).toEqual({ valid: true });
});
