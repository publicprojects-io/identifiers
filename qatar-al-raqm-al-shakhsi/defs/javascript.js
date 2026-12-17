// ==== qatar-al-raqm-al-shakhsi
function validateCompact(s) {
    // A QID is eleven digits.
    const e = checkDigits(s, [11]);
    if (e) return e;
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    return s[0] === "2" || s[0] === "3" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("2856341234"), { valid: false, error: "Length" });
    assert.deepEqual(validate("18563412345"), { valid: false, error: "Structure" });
});
