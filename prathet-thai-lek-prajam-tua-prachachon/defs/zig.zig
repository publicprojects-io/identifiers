// ==== prathet-thai-lek-prajam-tua-prachachon
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    if (checkDigits(s, &.{13})) |e| return e;
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first twelve digits are weighted 13 down to 2 from the left.
    const sum = weightedSum(d, &.{ 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2 });
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    if (@mod(11 - @mod(sum, 11), 10) == d[12]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0101700203514", .checksum);
}
