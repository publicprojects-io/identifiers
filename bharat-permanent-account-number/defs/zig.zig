// ==== bharat-permanent-account-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // A PAN is exactly ten characters.
    if (s.len != 10) return .length;
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s[0..5]) and isDigits(s[5..9]) and isUpper(s[9..]))) return .structure;
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if (byteIn(s[3], "ABCFGHJLPT") and field(s[5..9]) != 0) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("ABCPE1234", .length);
    try expect("ABCPE12345", .structure);
    try expect("ABCXE1234F", .structure);
    try expect("ABCPE0000F", .structure);
    try expect("ABCCE1234F", null);
}
