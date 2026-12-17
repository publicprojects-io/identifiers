// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A VOEN is ten digits.
    if (checkDigits(s, &.{10})) |e| return e;
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if (s[9] == '1' or s[9] == '2') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("140005742", .length);
    try expect("1400057423", .structure);
    try expect("1525855852", null);
}
