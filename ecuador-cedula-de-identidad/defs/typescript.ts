// ==== ecuador-cedula-de-identidad
function validateCompact(s: string): ErrorKind | null {
    // A cédula is exactly ten digits.
    const e = checkDigits(s, [10]);
    if (e) return e;
    const d = digitsOf(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    const province = field(s.slice(0, 2));
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province === 30) || (d[2] ?? 0) > 5) {
        return "Structure";
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    let sum = 0;
    d.slice(0, 9).forEach((n, i) => {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        const product = n * (i % 2 === 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    });
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - (sum % 10)) % 10 === d[9] ? null : "Checksum";
}
// TESTS
test("checks province abroad and person digit", () => {
    expect(validate("1710034065")).toEqual({ valid: true });
    expect(validate("3010034068")).toEqual({ valid: true });
    expect(validate("2510034065")).toEqual({ valid: false, error: "Structure" });
    expect(validate("1760034065")).toEqual({ valid: false, error: "Structure" });
    expect(validate("1710034066")).toEqual({ valid: false, error: "Checksum" });
});
