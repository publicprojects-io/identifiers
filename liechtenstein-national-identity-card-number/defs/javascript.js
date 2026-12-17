// ==== liechtenstein-national-identity-card-number
function validateCompact(s) {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    return lettersThenDigits(s, 2, 8) === null ? null : lettersThenDigits(s, 2, 9);
}
/**
 * Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
 * a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
 * `Length`, and letters and digits in the wrong places are `Structure`.
 *
 * @param {string} s
 * @param {number} letters
 * @param {number} digits
 * @returns {ErrorKind | null}
 */
function lettersThenDigits(s, letters, digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return "Characters";
    // The total length is fixed by the layout.
    if (s.length !== letters + digits) return "Length";
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.slice(0, letters)) && isDigits(s.slice(letters)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("ID0221435860"), { valid: false, error: "Length" });
    assert.deepEqual(validate("0D022143586"), { valid: false, error: "Structure" });
});
