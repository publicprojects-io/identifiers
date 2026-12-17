// ==== costa-rica-cedula-de-identidad
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    const e = checkDigits(s, [9, 10]);
    if (e) return e;
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    let t = s;
    if (t.length === 10) {
        if (!t.startsWith("0")) return "Structure";
        t = t.slice(1);
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return t.startsWith("0") ? "Structure" : null;
}
function compact(value: string): string {
    // Trim white space as Rust's str::trim does (the Unicode White_Space set). This differs
    // from String.prototype.trim: Rust also trims U+0085 and does not trim U+FEFF.
    const trimmed = value.replace(
        /^[\t\n\v\f\r \u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000]+|[\t\n\v\f\r \u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000]+$/g,
        "",
    );
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    const parts = trimmed.split("-");
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    const [province, volume, entry] = parts;
    if (
        parts.length === 3 &&
        province !== undefined &&
        volume !== undefined &&
        entry !== undefined &&
        parts.every((p) => isDigits(p)) &&
        province.length === 1 &&
        volume.length <= 4 &&
        entry.length <= 4
    ) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return province + volume.padStart(4, "0") + entry.padStart(4, "0");
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return stripSeparators(value);
}
// TESTS
test("reads the dashed form", () => {
    // The dashed form with short parts is zero-padded to nine digits.
    expect(compact("1-613-584")).toBe("106130584");
    // That padded form is then accepted.
    expect(validate("1-613-584")).toEqual({ valid: true });
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    expect(compact("\u00a01-613-584\u3000")).toBe("106130584");
    expect(validate("\u00a01-613-584\u3000")).toEqual({ valid: true });
    expect(validate("\u001c1-613-584")).toEqual({ valid: false, error: "Characters" });
    // The ten-digit form with a leading zero is accepted.
    expect(validate("0106130584")).toEqual({ valid: true });
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect(validate("0006130584")).toEqual({ valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    expect(validate("10613058")).toEqual({ valid: false, error: "Length" });
});
