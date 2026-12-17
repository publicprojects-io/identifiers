// ==== romania-cod-numeric-personal
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    const d = digitsOf(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] === 0) return "Structure";
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    const county = field(s.slice(7, 9));
    if (!((county >= 1 && county <= 46) || county === 51 || county === 52)) return "Structure";
    // Positions 4-5 are the month and 6-7 the day of birth.
    const month = field(s.slice(3, 5));
    const day = field(s.slice(5, 7));
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    let century: number | null;
    switch (d[0]) {
        case 1:
        case 2:
            century = 1900;
            break;
        case 3:
        case 4:
            century = 1800;
            break;
        case 5:
        case 6:
            century = 2000;
            break;
        default:
            century = null;
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    const dateOk =
        century !== null
            ? isCalendarDate(century + field(s.slice(1, 3)), month, day)
            : isMonthDay(month, day);
    // An impossible date is reported as Date.
    if (!dateOk) return "Date";
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    const remainder = weightedSum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder === 10 ? 1 : remainder) === d[12] ? null : "Checksum";
}
// TESTS
test("checks counties foreigners and remainder ten", () => {
    expect(validate("5000229510010")).toEqual({ valid: true });
    expect(validate("7990229010012")).toEqual({ valid: true });
    expect(validate("1800101010041")).toEqual({ valid: true });
    expect(validate("0800101221144")).toEqual({ valid: false, error: "Structure" });
    expect(validate("1800101471144")).toEqual({ valid: false, error: "Structure" });
    expect(validate("3000229010010")).toEqual({ valid: false, error: "Date" });
    expect(validate("1800101221145")).toEqual({ valid: false, error: "Checksum" });
});
