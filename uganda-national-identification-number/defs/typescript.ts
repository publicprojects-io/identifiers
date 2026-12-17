// ==== uganda-national-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // A NIN is exactly fourteen characters.
    if (s.length !== 14) return "Length";
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return isUpper(s.slice(0, 2)) && isDigits(s.slice(2, 10)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("CM90123456ABC")).toEqual({ valid: false, error: "Length" });
    expect(validate("C190123456ABCD")).toEqual({ valid: false, error: "Structure" });
    expect(validate("CM9012345AABCD")).toEqual({ valid: false, error: "Structure" });
    expect(validate("CF85012345678X")).toEqual({ valid: true });
});
