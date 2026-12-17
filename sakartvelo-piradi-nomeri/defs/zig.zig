// ==== sakartvelo-piradi-nomeri
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, &.{11});
}
// TESTS
test "covers_worked_cases" {
    try expect("0100101234", .length);
}
