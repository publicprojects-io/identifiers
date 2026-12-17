// ==== magyarorszag-taj-szam
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly nine (else Length).
    if (checkDigits(s, &.{9})) |e| return e;
    // Digit values: d[0..8] the serial, d[8] the check digit.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if (@mod(weightedSum(d, &.{ 3, 7, 3, 7, 3, 7, 3, 7 }), 10) == d[8]) return null;
    return .checksum;
}
// TESTS
test "checks_alternating_three_seven_weights" {
    try expect("111 111 110", null);
    try expect("123 456 788", null);
    try expect("111 111 111", .checksum);
}
