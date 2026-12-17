// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
function validateCompact(s: string): ErrorKind | null {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) return "Characters";
    // One letter and nine digits: ten characters.
    if (s.length !== 10) return "Length";
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!isUpper(s.charAt(0)) || !["1", "2", "8", "9"].includes(s.charAt(1)) || !isDigits(s.slice(1))) {
        return "Structure";
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    const code = Math.max(letters.indexOf(s.charAt(0)), 0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    const d = digitsOf(s.slice(1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const sum =
        Math.floor(code / 10) + (code % 10) * 9 + weightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + (d[8] ?? 0);
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 === 0 ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0123456789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("B123456789")).toEqual({ valid: false, error: "Checksum" });
});
