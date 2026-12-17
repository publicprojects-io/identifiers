// ==== viet-nam-can-cuoc-cong-dan
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, &.{12});
}
// TESTS
test "covers_worked_cases" {
    try expect("00108012345", .length);
}
