// ==== united-states-social-security-number
function validateCompact(s: string): ErrorKind | null {
    // An SSN is nine digits.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digits 1-3 are the area number.
    const area = field(s.slice(0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area === 0 || area === 666 || area >= 900 || s.slice(3, 5) === "00" || s.slice(5) === "0000") {
        return "Structure";
    }
    return null;
}
// TESTS
test("checks excluded area group and serial", () => {
    expect(validate("123-45-6789")).toEqual({ valid: true });
    expect(validate("000-45-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("666-45-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("900-45-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("123-00-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("123-45-0000")).toEqual({ valid: false, error: "Structure" });
});
