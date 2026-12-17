// ==== romania-pasaport
/// The longest compact form a valid value can have.
const max_compact_length: usize = 8;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 6);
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
    try expect("AB12345", .length);
    try expect("0B123456", .structure);
}
