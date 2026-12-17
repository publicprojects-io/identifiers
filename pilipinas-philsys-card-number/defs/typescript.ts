// ==== pilipinas-philsys-card-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, [16]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456789012")).toEqual({ valid: false, error: "Length" });
});
