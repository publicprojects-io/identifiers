// ==== sakartvelo-piradi-nomeri
function validateCompact(s) {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, [11]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("0100101234"), { valid: false, error: "Length" });
});
