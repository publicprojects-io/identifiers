// ==== pilipinas-philsys-card-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, &.{16});
}
// TESTS
test "covers_worked_cases" {
    try expect("123456789012", .length);
}
