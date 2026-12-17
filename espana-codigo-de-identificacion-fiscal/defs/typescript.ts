// ==== espana-codigo-de-identificacion-fiscal
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Eight digits plus one letter: nine characters (else Length).
    if (s.length !== 9) return "Length";
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!isDigits(s.slice(0, 8)) || !isUpper(s.slice(8, 9))) return "Structure";
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    const table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23).
    const index = number(s.slice(0, 8)) % 23;
    // Position 9 must be that letter; otherwise Checksum.
    return table.charAt(index) === s.charAt(8) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("99111222J")).toEqual({ valid: true });
    expect(validate("99111222M")).toEqual({ valid: false, error: "Checksum" });
});
