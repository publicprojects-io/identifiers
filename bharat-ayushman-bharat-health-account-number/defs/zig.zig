// ==== bharat-ayushman-bharat-health-account-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, &.{14});
}
// TESTS
test "covers_worked_cases" {
    try expect("1234567890123", .length);
}
