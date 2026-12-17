// ==== eire-individual-health-identifier
function validateCompact(s) {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return checkDigits(s, [10]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("123456789"), { valid: false, error: "Length" });
});
