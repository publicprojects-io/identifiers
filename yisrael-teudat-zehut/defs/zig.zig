// ==== yisrael-teudat-zehut
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // The full nine-digit form, including leading zeros, is required.
    if (checkDigits(s, &.{9})) |e| return e;
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    var total: i64 = 0;
    for (s, 0..) |c, i| {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        const product = digitValue(c) * @as(i64, if (i % 2 == 0) 1 else 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += if (product > 9) product - 9 else product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    if (@mod(total, 10) == 0) return null;
    return .checksum;
}
// TESTS
test "checks_nine_digits_and_luhn" {
    try expect("000000018", null);
    try expect("18", .length);
    try expect("000000019", .checksum);
}
