// ==== libya-al-raqm-al-watani
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A national number is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' or s[0] == '2')) return .structure;
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    const year = field(s[1..5]);
    if (year >= 1900 and year <= 2099) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("11980001234", .length);
    try expect("319800012345", .structure);
    try expect("118800012345", .structure);
    try expect("220050012345", null);
}
