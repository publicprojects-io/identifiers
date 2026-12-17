// ==== uganda-national-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // A NIN is exactly fourteen characters.
    if (s.len != 14) return .length;
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if (isUpper(s[0..2]) and isDigits(s[2..10])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("CM90123456ABC", .length);
    try expect("C190123456ABCD", .structure);
    try expect("CM9012345AABCD", .structure);
    try expect("CF85012345678X", null);
}
