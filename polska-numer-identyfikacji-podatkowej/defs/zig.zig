// ==== polska-numer-identyfikacji-podatkowej
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    const remainder = @mod(weightedSum(d, &.{ 6, 5, 7, 2, 3, 4, 5, 6, 7 }), 11);
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    if (remainder != 10 and remainder == d[9]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0234563218", .checksum);
}
