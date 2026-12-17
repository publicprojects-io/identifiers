// ==== portugal-numero-de-identificacao-fiscal
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly nine (else Length).
    if (checkDigits(s, &.{9})) |e| return e;
    // Digit values: d[0..8] the number, d[8] the check digit.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    const check = 11 - @mod(weightedSum(d, &.{ 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    if ((if (check >= 10) 0 else check) == d[8]) return null;
    return .checksum;
}
// TESTS
test "checks_ten_and_eleven_map_to_zero" {
    try expect("123456789", null);
    try expect("200000080", null);
    try expect("200000020", null);
    try expect("123456780", .checksum);
}
