// ==== bharat-permanent-account-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // A PAN is exactly ten characters.
    if (s.length !== 10) return "Length";
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s.slice(0, 5)) && isDigits(s.slice(5, 9)) && isUpper(s.slice(9)))) return "Structure";
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return "ABCFGHJLPT".includes(s.slice(3, 4)) && field(s.slice(5, 9)) !== 0 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("ABCPE1234")).toEqual({ valid: false, error: "Length" });
    expect(validate("ABCPE12345")).toEqual({ valid: false, error: "Structure" });
    expect(validate("ABCXE1234F")).toEqual({ valid: false, error: "Structure" });
    expect(validate("ABCPE0000F")).toEqual({ valid: false, error: "Structure" });
    expect(validate("ABCCE1234F")).toEqual({ valid: true });
});
