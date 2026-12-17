// ==== magyarorszag-taj-szam
function validateCompact(s) {
    // Only digits (else Characters), exactly nine (else Length).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digit values: d[0..8] the serial, d[8] the check digit.
    const d = digitsOf(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    return weightedSum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 === d[8] ? null : "Checksum";
}
// TESTS
test("checks alternating three seven weights", () => {
    assert.deepEqual(validate("111 111 110"), { valid: true });
    assert.deepEqual(validate("123 456 788"), { valid: true });
    assert.deepEqual(validate("111 111 111"), { valid: false, error: "Checksum" });
});
