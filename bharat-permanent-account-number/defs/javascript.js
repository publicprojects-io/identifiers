// ==== bharat-permanent-account-number
function validateCompact(s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // A PAN is exactly ten characters.
    if (s.length !== 10) return "Length";
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s.slice(0, 5)) && isDigits(s.slice(5, 9)) && isUpper(s.slice(9)))) return "Structure";
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return "ABCFGHJLPT".includes(s.slice(3, 4)) && field(s.slice(5, 9)) !== 0 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("ABCPE1234"), { valid: false, error: "Length" });
    assert.deepEqual(validate("ABCPE12345"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("ABCXE1234F"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("ABCPE0000F"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("ABCCE1234F"), { valid: true });
});
