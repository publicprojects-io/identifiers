// ==== peru-documento-nacional-de-identidad
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!isUpperAlnum(s)) return "Characters";
    // Eight digits alone, or eight digits plus the check character.
    if (s.length !== 8 && s.length !== 9) return "Length";
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!isDigits(s.slice(0, 8))) return "Characters";
    // Without the optional check character there is nothing more to verify.
    if (s.length === 8) return null;
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    const r = weightedSum(digitsOf(s.slice(0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    const check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    return "65432110987"[r] === check || "KJIHGFEDCBA"[r] === check ? null : "Checksum";
}
// TESTS
test("accepts with or without the check character", () => {
    // The bare eight-digit number has no check to fail.
    expect(validate("10117410")).toEqual({ valid: true });
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect(validate("10117410-G")).toEqual({ valid: true });
    // A wrong check digit is rejected.
    expect(validate("10117410-3")).toEqual({ valid: false, error: "Checksum" });
});

test("covers worked cases", () => {
    expect(validate("1011741020")).toEqual({ valid: false, error: "Length" });
});
