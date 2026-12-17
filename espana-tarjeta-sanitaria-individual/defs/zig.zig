// ==== espana-tarjeta-sanitaria-individual
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) return .characters;
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (s.len >= 8 and s.len <= 16) return null;
    return .length;
}
// TESTS
test "covers_worked_cases" {
    try expect("00000000000000000000", .length);
}
