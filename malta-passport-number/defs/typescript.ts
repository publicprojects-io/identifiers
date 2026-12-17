// ==== malta-passport-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, [7]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456")).toEqual({ valid: false, error: "Length" });
});
