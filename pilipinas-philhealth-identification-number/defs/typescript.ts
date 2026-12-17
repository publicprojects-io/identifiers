// ==== pilipinas-philhealth-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return checkDigits(s, [12]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("12345678901")).toEqual({ valid: false, error: "Length" });
});
