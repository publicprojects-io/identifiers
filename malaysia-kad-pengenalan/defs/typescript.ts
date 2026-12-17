// ==== malaysia-kad-pengenalan
function validateCompact(s: string): ErrorKind | null {
    // A MyKad number is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return isMonthDay(field(s.slice(2, 4)), field(s.slice(4, 6))) ? null : "Date";
}
// TESTS
test("checks month day and leap day", () => {
    expect(validate("800101-14-5678")).toEqual({ valid: true });
    expect(validate("990229-14-5678")).toEqual({ valid: true });
    expect(validate("800230-14-5678")).toEqual({ valid: false, error: "Date" });
});
