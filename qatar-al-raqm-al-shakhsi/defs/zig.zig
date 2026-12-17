// ==== qatar-al-raqm-al-shakhsi
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A QID is eleven digits.
    if (checkDigits(s, &.{11})) |e| return e;
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if (s[0] == '2' or s[0] == '3') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("2856341234", .length);
    try expect("18563412345", .structure);
}
