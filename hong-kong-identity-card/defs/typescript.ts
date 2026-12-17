// ==== hong-kong-identity-card
function validateCompact(s: string): ErrorKind | null {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) return "Characters";
    // The number of leading letters: one for most cards, two for some later series.
    const letters = (/^[A-Z]*/.exec(s)?.[0] ?? "").length;
    const last = s.slice(-1);
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    const shape =
        letters >= 1 &&
        letters <= 2 &&
        s.length === letters + 7 &&
        isDigits(s.slice(letters, letters + 6)) &&
        /^[0-9A]$/.test(last);
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) return s.length >= 8 && s.length <= 9 ? "Structure" : "Length";
    // Letter values: A is 10 through Z at 35.
    const letter = (c: number): number => c - 65 + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. The character at index
    // letters - 1 is the last letter.
    const values = [letters === 1 ? 36 : letter(s.charCodeAt(0)), letter(s.charCodeAt(letters - 1))];
    // Then the six digits, giving eight values in all.
    values.push(...digitsOf(s.slice(letters, letters + 6)));
    // The eight values are weighted 9 down to 2 from the left.
    const sum = weightedSum(values, [9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    const n = 11 - (sum % 11);
    const expected = n === 11 ? "0" : n === 10 ? "A" : String(n);
    // The computed character must equal the last character, else Checksum.
    return expected === last ? null : "Checksum";
}
function compact(value: string): string {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return stripSeparators(value).replace(/[()]/g, "");
}
// TESTS
test("checks one and two letter prefixes", () => {
    expect(validate("A123456(3)")).toEqual({ valid: true });
    expect(validate("AB123402(A)")).toEqual({ valid: true });
    expect(validate("A123404(0)")).toEqual({ valid: true });
    expect(validate("ABC12345(6)")).toEqual({ valid: false, error: "Structure" });
    expect(validate("A123456(B)")).toEqual({ valid: false, error: "Structure" });
    expect(validate("A123456(4)")).toEqual({ valid: false, error: "Checksum" });
});
