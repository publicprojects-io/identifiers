// ==== bharat-aadhaar
function validateCompact(s: string): ErrorKind | null {
    // An Aadhaar number is always twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s.startsWith("0") || s.startsWith("1")) return "Structure";
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeffValid(s) ? null : "Checksum";
}
// TESTS
test("rejects a leading one and a wrong check", () => {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect(validate("1341 2341 2346")).toEqual({ valid: false, error: "Structure" });
    // The example number with its last digit changed fails the Verhoeff check.
    expect(validate("2341 2341 2345")).toEqual({ valid: false, error: "Checksum" });
});
