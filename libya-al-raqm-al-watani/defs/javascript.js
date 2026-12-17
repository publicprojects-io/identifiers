// ==== libya-al-raqm-al-watani
function validateCompact(s) {
    // A national number is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] === "1" || s[0] === "2")) return "Structure";
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    const year = field(s.slice(1, 5));
    return year >= 1900 && year <= 2099 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("11980001234"), { valid: false, error: "Length" });
    assert.deepEqual(validate("319800012345"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("118800012345"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("220050012345"), { valid: true });
});
