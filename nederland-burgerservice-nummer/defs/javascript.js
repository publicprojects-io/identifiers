// ==== nederland-burgerservice-nummer
function validateCompact(s) {
    // Only digits (else Characters), exactly nine (else Length).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digit values (JavaScript numbers are signed, as the last digit has a negative weight).
    const d = digitsOf(s);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    const sum = weightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2, -1]);
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    return sum % 11 === 0 && sum !== 0 ? null : "Checksum";
}
// TESTS
test("checks elfproef and rejects all zeros", () => {
    assert.deepEqual(validate("111222333"), { valid: true });
    assert.deepEqual(validate("000000000"), { valid: false, error: "Checksum" });
    assert.deepEqual(validate("111222334"), { valid: false, error: "Checksum" });
});
