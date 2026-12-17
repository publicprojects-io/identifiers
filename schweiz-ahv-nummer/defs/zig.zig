// ==== schweiz-ahv-nummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!startsWith(s, "756")) return .structure;
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    var sum: i64 = 0;
    for (d[0..12], 0..) |n, i| {
        sum += n * @as(i64, if (i % 2 == 0) 1 else 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    if (@mod(10 - @mod(sum, 10), 10) == d[12]) return null;
    return .checksum;
}
// TESTS
test "checks_country_prefix_and_ean13" {
    try expect("756.9217.0706.00", null);
    try expect("755.9217.0769.85", .structure);
    try expect("756.9217.0769.84", .checksum);
}
