// ==== bharat-ayushman-bharat-health-account-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, [14]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1234567890123")).toEqual({ valid: false, error: "Length" });
});
