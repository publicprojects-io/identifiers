// ==== lietuva-pasas
function validateCompact(s) {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, [8]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("1234567"), { valid: false, error: "Length" });
});
