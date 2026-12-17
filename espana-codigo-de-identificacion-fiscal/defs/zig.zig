// ==== espana-codigo-de-identificacion-fiscal
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Eight digits plus one letter: nine characters (else Length).
    if (s.len != 9) return .length;
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!isDigits(s[0..8]) or !isAsciiUpper(s[8])) return .structure;
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    const table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the
    // conversion to an index always fits).
    const index: usize = @intCast(@mod(number(s[0..8]), 23));
    // Position 9 must be that letter; otherwise Checksum.
    if (table[index] == s[8]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("99111222J", null);
    try expect("99111222M", .checksum);
}
