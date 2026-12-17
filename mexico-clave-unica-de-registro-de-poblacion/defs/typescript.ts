// ==== mexico-clave-unica-de-registro-de-poblacion
function validateCompact(s: string): ErrorKind | null {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    const chars = [...s];
    if (chars.length === 0 || !chars.every((c) => /^[0-9A-Z]$/.test(c) || c === "Ñ")) {
        return "Characters";
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (chars.length !== 18) return "Length";
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if (s.includes("Ñ")) return "Structure";
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    const shape =
        isUpper(s.slice(0, 4)) &&
        isDigits(s.slice(4, 10)) &&
        ["H", "M", "X"].includes(s.charAt(10)) &&
        isUpper(s.slice(11, 16)) &&
        isUpperAlnum(s.slice(16, 17)) &&
        isDigits(s.slice(17, 18));
    // A character of the right kind in the wrong place is Structure.
    if (!shape) return "Structure";
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!isMonthDay(field(s.slice(6, 8)), field(s.slice(8, 10)))) return "Date";
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    const value = (c: number): number => {
        if (c >= 48 && c <= 57) return c - 48;
        if (c >= 65 && c <= 78) return c - 65 + 10;
        return c - 65 + 11;
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    let sum = 0;
    for (let i = 0; i < 17; i++) sum += value(s.charCodeAt(i)) * (18 - i);
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - (sum % 10)) % 10 === s.charCodeAt(17) - 48 ? null : "Checksum";
}
function compact(value: string): string {
    // A CURP has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
test("covers worked cases", () => {
    expect(validate("GODE561231HDFRRN0")).toEqual({ valid: false, error: "Length" });
    expect(validate("0ODE561231HDFRRN00")).toEqual({ valid: false, error: "Structure" });
    expect(validate("GODE560231HDFRRN00")).toEqual({ valid: false, error: "Date" });
    expect(validate("AODE561231HDFRRN00")).toEqual({ valid: false, error: "Checksum" });
});

test("checks sex letter and enye", () => {
    expect(validate("GODE560229XDFRRN04")).toEqual({ valid: true });
    expect(validate("GODE561231\u00d1DFRRN00")).toEqual({ valid: false, error: "Structure" });
    expect(validate("GODE561231ZDFRRN00")).toEqual({ valid: false, error: "Structure" });
});
