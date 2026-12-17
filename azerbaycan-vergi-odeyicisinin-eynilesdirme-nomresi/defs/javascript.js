// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
function validateCompact(s) {
    // A VOEN is ten digits.
    const e = checkDigits(s, [10]);
    if (e) return e;
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return s[9] === "1" || s[9] === "2" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("140005742"), { valid: false, error: "Length" });
    assert.deepEqual(validate("1400057423"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("1525855852"), { valid: true });
});
