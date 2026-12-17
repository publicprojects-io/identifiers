// ==== alba-community-health-index
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten of them (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!isMonthDay(field(s.slice(2, 4)), field(s.slice(0, 2)))) return "Date";
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    const d = digitsOf(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    const remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    const check = remainder === 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check === 10 || check !== d[9]) return "Checksum";
    // Date and check digit are both valid.
    return null;
}
// TESTS
test("rejects wrong check and bad date", () => {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect(validate("0101801239")).toEqual({ valid: false, error: "Checksum" });
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect(validate("3201801238")).toEqual({ valid: false, error: "Date" });
    // Nine digits is one short of the required ten.
    expect(validate("010101001")).toEqual({ valid: false, error: "Length" });
});
