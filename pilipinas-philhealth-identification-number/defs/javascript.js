// ==== pilipinas-philhealth-identification-number
function validateCompact(s) {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return checkDigits(s, [12]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("12345678901"), { valid: false, error: "Length" });
});
