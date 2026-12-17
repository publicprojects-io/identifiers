// ==== colombia-cedula-de-ciudadania
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return checkDigits(s, &.{ 6, 7, 8, 9, 10 });
}
// TESTS
test "covers_worked_cases" {
    try expect("10203040500", .length);
}
