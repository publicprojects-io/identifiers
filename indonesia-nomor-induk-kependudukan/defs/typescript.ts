// ==== indonesia-nomor-induk-kependudukan
function validateCompact(s: string): ErrorKind | null {
    // A NIK is sixteen digits.
    const e = checkDigits(s, [16]);
    if (e) return e;
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.startsWith("00")) return "Structure";
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    let day = field(s.slice(6, 8));
    if (day > 40) day -= 40;
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return isMonthDay(field(s.slice(8, 10)), day) ? null : "Date";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0071014501800001")).toEqual({ valid: false, error: "Structure" });
});
