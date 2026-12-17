// ==== iran-kod-e-melli
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A national code is ten digits (the first three identify the issuing office).
    if (checkDigits(s, &.{10})) |e| return e;
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    var same = true;
    for (s) |c| {
        if (c != s[0]) same = false;
    }
    if (same) return .structure;
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    const remainder = @mod(weightedSum(d, &.{ 10, 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    const check = if (remainder < 2) remainder else 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    if (check == d[9]) return null;
    return .checksum;
}
// TESTS
test "checks_repeated_digits_and_low_remainders" {
    try expect("0499370899", null);
    try expect("0499370090", null);
    try expect("0499370041", null);
    try expect("1111111111", .structure);
    try expect("0499370890", .checksum);
}
