// ==== france-numero-d-identification-au-repertoire
function validateCompact(s: string): ErrorKind | null {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (!/^[0-9AB]+$/.test(s)) return "Characters";
    // Thirteen-character body plus a two-digit key.
    if (s.length !== 15) return "Length";
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const department = s.slice(5, 7);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        !isDigits(s.slice(0, 5)) ||
        !(isDigits(department) || department === "2A" || department === "2B") ||
        !isDigits(s.slice(7))
    ) {
        return "Structure";
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    const body = s.slice(0, 13).replaceAll("2A", "19").replaceAll("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    return 97 - modulo(body, 97) === number(s.slice(13)) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("A55081416802538")).toEqual({ valid: false, error: "Structure" });
    expect(validate("055081416802538")).toEqual({ valid: false, error: "Checksum" });
});
