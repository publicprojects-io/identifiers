// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) return .characters;
    // One letter and nine digits: ten characters.
    if (s.len != 10) return .length;
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!isAsciiUpper(s[0]) or !byteIn(s[1], "1289") or !isDigits(s[1..])) return .structure;
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    const code: i64 = @as(i64, @intCast(std.mem.indexOfScalar(u8, letters, s[0]) orelse 0)) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s[1..], &buf);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const sum = @divTrunc(code, 10) + @mod(code, 10) * 9 + weightedSum(d, &.{ 8, 7, 6, 5, 4, 3, 2, 1 }) + d[8];
    // The total must be a multiple of 10, else Checksum.
    if (@mod(sum, 10) == 0) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0123456789", .structure);
    try expect("B123456789", .checksum);
}
