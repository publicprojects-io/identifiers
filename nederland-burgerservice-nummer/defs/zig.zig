// ==== nederland-burgerservice-nummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly nine (else Length).
    if (checkDigits(s, &.{9})) |e| return e;
    // Signed digit values, because the last digit has a negative weight.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    const sum = weightedSum(d, &.{ 9, 8, 7, 6, 5, 4, 3, 2, -1 });
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    if (@mod(sum, 11) == 0 and sum != 0) return null;
    return .checksum;
}
// TESTS
test "checks_elfproef_and_rejects_all_zeros" {
    try expect("111222333", null);
    try expect("000000000", .checksum);
    try expect("111222334", .checksum);
}
