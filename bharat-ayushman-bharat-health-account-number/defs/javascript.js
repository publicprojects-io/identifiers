// ==== bharat-ayushman-bharat-health-account-number
function validateCompact(s) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, [14]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("1234567890123"), { valid: false, error: "Length" });
});
