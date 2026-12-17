// ==== turkiye-tc-kimlik-numarasi
function validateCompact(s) {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Numbers are never issued with a leading zero (Structure).
    if (s.startsWith("0")) return "Structure";
    // Signed digit values, because the first check subtracts and can go negative (JavaScript
    // numbers are signed already).
    const d = digitsOf(s);
    /** @type {(i: number) => number} */
    const at = (i) => d[i] ?? 0;
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    const odd = at(0) + at(2) + at(4) + at(6) + at(8);
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    const even = at(1) + at(3) + at(5) + at(7);
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // The Euclidean remainder keeps the result in 0..10 even when the difference is negative.
    if ((((odd * 7 - even) % 10) + 10) % 10 !== d[9]) return "Checksum";
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    const sum = d.slice(0, 10).reduce((a, b) => a + b, 0);
    return sum % 10 === d[10] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("00000000146"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("20000000146"), { valid: false, error: "Checksum" });
});
