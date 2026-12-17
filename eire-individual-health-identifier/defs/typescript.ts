// ==== eire-individual-health-identifier
function validateCompact(s: string): ErrorKind | null {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return checkDigits(s, [10]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456789")).toEqual({ valid: false, error: "Length" });
});
