// ==== south-africa-identity-number
function validateCompact(s: string): ErrorKind | null {
    // A South African ID number is thirteen digits.
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!isMonthDay(field(s.slice(2, 4)), field(s.slice(4, 6)))) return "Date";
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] !== "0" && s[10] !== "1") return "Structure";
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("8001015009287")).toEqual({ valid: false, error: "Structure" });
});
