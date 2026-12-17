// ==== sakartvelo-piradi-nomeri
function validateCompact(s: string): ErrorKind | null {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, [11]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0100101234")).toEqual({ valid: false, error: "Length" });
});
