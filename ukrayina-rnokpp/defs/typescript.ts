// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
function validateCompact(s: string): ErrorKind | null {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    const e = checkDigits(s, [10]);
    if (e) return e;
    // JavaScript numbers are signed, so the negative first weight needs no special type.
    const d = digitsOf(s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    const sum = weightedSum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7]);
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return (((sum % 11) + 11) % 11) % 10 === d[9] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("300632185")).toEqual({ valid: false, error: "Length" });
    expect(validate("0006321856")).toEqual({ valid: false, error: "Checksum" });
});
