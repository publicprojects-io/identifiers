// ==== portugal-numero-de-identificacao-fiscal
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly nine (else Length).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digit values: d[0..8] the number, d[8] the check digit.
    const d = digitsOf(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    const check = 11 - (weightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11);
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) === d[8] ? null : "Checksum";
}
// TESTS
test("checks ten and eleven map to zero", () => {
    expect(validate("123456789")).toEqual({ valid: true });
    expect(validate("200000080")).toEqual({ valid: true });
    expect(validate("200000020")).toEqual({ valid: true });
    expect(validate("123456780")).toEqual({ valid: false, error: "Checksum" });
});
