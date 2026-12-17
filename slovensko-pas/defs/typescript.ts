// ==== slovensko-pas
function validateCompact(s: string): ErrorKind | null {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 7);
}
/**
 * Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
 * a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
 * `Length`, and letters and digits in the wrong places are `Structure`.
 */
function lettersThenDigits(s: string, letters: number, digits: number): ErrorKind | null {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return "Characters";
    // The total length is fixed by the layout.
    if (s.length !== letters + digits) return "Length";
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.slice(0, letters)) && isDigits(s.slice(letters)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("AB123456")).toEqual({ valid: false, error: "Length" });
    expect(validate("0B1234567")).toEqual({ valid: false, error: "Structure" });
});
