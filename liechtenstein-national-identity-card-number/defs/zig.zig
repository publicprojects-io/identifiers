// ==== liechtenstein-national-identity-card-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (lettersThenDigits(s, 2, 8) == null) return null;
    return lettersThenDigits(s, 2, 9);
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn lettersThenDigits(s: []const u8, letters: usize, digits: usize) ?ErrorKind {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return .characters;
    // The total length is fixed by the layout.
    if (s.len != letters + digits) return .length;
    // The prefix must be all letters and the rest all digits.
    if (isUpper(s[0..letters]) and isDigits(s[letters..])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("ID0221435860", .length);
    try expect("0D022143586", .structure);
}
