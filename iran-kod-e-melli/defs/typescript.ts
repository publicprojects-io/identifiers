// ==== iran-kod-e-melli
function validateCompact(s: string): ErrorKind | null {
    // A national code is ten digits (the first three identify the issuing office).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if ([...s].every((c) => c === s[0])) return "Structure";
    const d = digitsOf(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    const remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    const check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check === d[9] ? null : "Checksum";
}
// TESTS
test("checks repeated digits and low remainders", () => {
    expect(validate("0499370899")).toEqual({ valid: true });
    expect(validate("0499370090")).toEqual({ valid: true });
    expect(validate("0499370041")).toEqual({ valid: true });
    expect(validate("1111111111")).toEqual({ valid: false, error: "Structure" });
    expect(validate("0499370890")).toEqual({ valid: false, error: "Checksum" });
});
