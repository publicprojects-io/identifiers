// ==== schweiz-ahv-nummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!s.startsWith("756")) return "Structure";
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    const d = digitsOf(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    let sum = 0;
    d.slice(0, 12).forEach((n, i) => {
        sum += n * (i % 2 === 0 ? 1 : 3);
    });
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - (sum % 10)) % 10 === d[12] ? null : "Checksum";
}
// TESTS
test("checks country prefix and ean13", () => {
    expect(validate("756.9217.0706.00")).toEqual({ valid: true });
    expect(validate("755.9217.0769.85")).toEqual({ valid: false, error: "Structure" });
    expect(validate("756.9217.0769.84")).toEqual({ valid: false, error: "Checksum" });
});
