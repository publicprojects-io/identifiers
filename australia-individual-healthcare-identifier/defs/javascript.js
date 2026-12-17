// ==== australia-individual-healthcare-identifier
function validateCompact(s) {
    // An IHI is sixteen digits, in the same format as a card number.
    const e = checkDigits(s, [16]);
    if (e) return e;
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.startsWith("800360")) return "Structure";
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("800360876543210"), { valid: false, error: "Length" });
    assert.deepEqual(validate("0003608765432109"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("8003600765432109"), { valid: false, error: "Checksum" });
});
