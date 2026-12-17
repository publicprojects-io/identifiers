// ==== pilipinas-philsys-card-number
function validateCompact(s) {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, [16]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("123456789012"), { valid: false, error: "Length" });
});
