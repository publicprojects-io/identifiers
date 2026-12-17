// ==== yisrael-teudat-zehut
function validateCompact(s: string): ErrorKind | null {
    // The full nine-digit form, including leading zeros, is required.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    let total = 0;
    digitsOf(s).forEach((n, i) => {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        const product = n * (i % 2 === 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    });
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 === 0 ? null : "Checksum";
}
// TESTS
test("checks nine digits and luhn", () => {
    expect(validate("000000018")).toEqual({ valid: true });
    expect(validate("18")).toEqual({ valid: false, error: "Length" });
    expect(validate("000000019")).toEqual({ valid: false, error: "Checksum" });
});
