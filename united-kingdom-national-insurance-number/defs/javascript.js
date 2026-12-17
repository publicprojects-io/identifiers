// ==== united-kingdom-national-insurance-number
function validateCompact(s) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.length !== 9) return "Length";
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    /** @type {(c: string) => boolean} */
    const firstOk = (c) => c >= "A" && c <= "Z" && !"DFIQUV".includes(c);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    const shape =
        firstOk(s.charAt(0)) &&
        firstOk(s.charAt(1)) &&
        s.charAt(1) !== "O" &&
        isDigits(s.slice(2, 8)) &&
        s.charAt(8) >= "A" &&
        s.charAt(8) <= "D";
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"].includes(s.slice(0, 2))) {
        return "Structure";
    }
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
test("covers prose example", () => {
    assert.deepEqual(validate("AB123456A"), { valid: true });
});
