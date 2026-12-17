// ==== lietuva-pasas
function validateCompact(s: string): ErrorKind | null {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, [8]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1234567")).toEqual({ valid: false, error: "Length" });
});
