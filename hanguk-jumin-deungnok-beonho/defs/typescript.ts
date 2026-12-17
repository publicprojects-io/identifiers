// ==== hanguk-jumin-deungnok-beonho
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century: number;
    switch (s[6]) {
        case "9":
        case "0":
            century = 1800;
            break;
        case "1":
        case "2":
        case "5":
        case "6":
            century = 1900;
            break;
        default:
            century = 2000;
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    return isCalendarDate(century + field(s.slice(0, 2)), field(s.slice(2, 4)), field(s.slice(4, 6))) ? null : "Date";
}
// TESTS
test("uses the century digit", () => {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect(validate("000229-3000000")).toEqual({ valid: true });
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect(validate("000229-1000000")).toEqual({ valid: false, error: "Date" });
});

test("covers worked cases", () => {
    expect(validate("800101123456")).toEqual({ valid: false, error: "Length" });
});
