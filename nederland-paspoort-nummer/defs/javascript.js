// ==== nederland-paspoort-nummer
function validateCompact(s) {
    // Dutch passports and identity cards share one document-number layout.
    return dutchDocumentNumber(s);
}
/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters
 * (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
 * (else `Structure`). No check digit is published, so none is applied.
 *
 * @param {string} s
 * @returns {ErrorKind | null}
 */
function dutchDocumentNumber(s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // The document number is always nine characters.
    if (s.length !== 9) return "Length";
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const shape = isUpper(s.slice(0, 2)) && isDigits(s.slice(8, 9)) && !s.includes("O");
    // Any deviation from that layout is a Structure error.
    return shape ? null : "Structure";
}
// TESTS
test("rejects the letter o", () => {
    // The letter O is never used in a document number.
    assert.deepEqual(validate("SPOCI2014"), { valid: false, error: "Structure" });
    // The second character must be a letter, not a digit.
    assert.deepEqual(validate("S1ECI2014"), { valid: false, error: "Structure" });
    // The last character must be a digit.
    assert.deepEqual(validate("SPECI201X"), { valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    assert.deepEqual(validate("SPECI201"), { valid: false, error: "Length" });
});
