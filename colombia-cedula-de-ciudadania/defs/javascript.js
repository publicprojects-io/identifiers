// ==== colombia-cedula-de-ciudadania
function validateCompact(s) {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return checkDigits(s, [6, 7, 8, 9, 10]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("10203040500"), { valid: false, error: "Length" });
});
