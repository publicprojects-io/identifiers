// ==== viet-nam-can-cuoc-cong-dan
function validateCompact(s: string): ErrorKind | null {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, [12]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("00108012345")).toEqual({ valid: false, error: "Length" });
});
