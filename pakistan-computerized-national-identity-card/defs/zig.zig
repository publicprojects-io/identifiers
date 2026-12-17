// ==== pakistan-computerized-national-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters), thirteen of them (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (s[0] >= '1' and s[0] <= '7') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("352021234567", .length);
    try expect("0520212345671", .structure);
}
