// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters), fourteen of them (else Length).
    const e = checkDigits(s, [14]);
    if (e) return e;
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    const first = s.charCodeAt(0);
    return first >= 49 && first <= 54 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("3123456789012")).toEqual({ valid: false, error: "Length" });
    expect(validate("01234567890123")).toEqual({ valid: false, error: "Structure" });
});
