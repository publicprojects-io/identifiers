// ==== ellada-dematerialised-securities-system
function validateCompact(s: string): ErrorKind | null {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, [10]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456789")).toEqual({ valid: false, error: "Length" });
});
