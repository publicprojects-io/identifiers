// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters), fourteen of them (else Length).
    if (checkDigits(s, &.{14})) |e| return e;
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (s[0] >= '1' and s[0] <= '6') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("3123456789012", .length);
    try expect("01234567890123", .structure);
}
