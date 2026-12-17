// ==== polska-numer-identyfikacji-podatkowej
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    const d = digitsOf(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    const remainder = weightedSum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return remainder !== 10 && remainder === d[9] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0234563218")).toEqual({ valid: false, error: "Checksum" });
});
