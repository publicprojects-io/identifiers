// ==== viet-nam-can-cuoc-cong-dan
function validateCompact(s) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, [12]);
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("00108012345"), { valid: false, error: "Length" });
});
