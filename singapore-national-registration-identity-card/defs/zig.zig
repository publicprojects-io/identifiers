// ==== singapore-national-registration-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) return .characters;
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.len != 9) return .length;
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!byteIn(s[0], "STFG") or !isDigits(s[1..8]) or !isAsciiUpper(s[8])) return .structure;
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    const offset: i64 = if (s[0] == 'T' or s[0] == 'G') 4 else 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    var buf: [7]i64 = undefined;
    const sum = weightedSum(digitsOf(s[1..8], &buf), &.{ 2, 7, 6, 5, 4, 3, 2 }) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const table: []const u8 = if (s[0] == 'S' or s[0] == 'T') "JZIHGFEDCBA" else "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    if (table[@intCast(@mod(sum, 11))] == s[8]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("S1234567", .length);
    try expect("01234567D", .structure);
    try expect("F1234567D", .checksum);
}
