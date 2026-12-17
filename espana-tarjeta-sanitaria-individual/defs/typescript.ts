// ==== espana-tarjeta-sanitaria-individual
function validateCompact(s: string): ErrorKind | null {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) return "Characters";
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return s.length >= 8 && s.length <= 16 ? null : "Length";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("00000000000000000000")).toEqual({ valid: false, error: "Length" });
});
