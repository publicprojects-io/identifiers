// ==== malta-passport-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 7;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, &.{7});
}
// TESTS
test "covers_worked_cases" {
    try expect("123456", .length);
}
