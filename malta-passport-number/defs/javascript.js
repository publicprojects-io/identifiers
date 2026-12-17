// ==== malta-passport-number
function validateCompact(s) {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, [7]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("123456"), { valid: false, error: "Length" });
});
