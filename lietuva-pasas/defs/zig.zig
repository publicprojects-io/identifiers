// ==== lietuva-pasas
/// The longest compact form a valid value can have.
const max_compact_length: usize = 8;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, &.{8});
}
// TESTS
test "covers_worked_cases" {
    try expect("1234567", .length);
}
