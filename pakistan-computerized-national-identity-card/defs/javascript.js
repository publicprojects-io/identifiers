// ==== pakistan-computerized-national-identity-card
function validateCompact(s) {
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    const first = s.charCodeAt(0);
    return first >= 49 && first <= 55 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("352021234567"), { valid: false, error: "Length" });
    assert.deepEqual(validate("0520212345671"), { valid: false, error: "Structure" });
});
