// ==== argentina-codigo-unico-de-identificacion-laboral
function validateCompact(s: string): ErrorKind | null {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!["20", "23", "24", "27", "30", "33", "34"].includes(s.slice(0, 2))) return "Structure";
    const d = digitsOf(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    const n = 11 - (weightedSum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    const check = n === 11 ? 0 : n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check !== 10 && check === d[10] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("2012345678")).toEqual({ valid: false, error: "Length" });
    expect(validate("00123456786")).toEqual({ valid: false, error: "Structure" });
    expect(validate("30123456786")).toEqual({ valid: false, error: "Checksum" });
});
