// ==== hong-kong-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

/// Letter values: A is 10 through Z at 35.
fn letterValue(c: u8) i64 {
    return @as(i64, c) - 'A' + 10;
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) return .characters;
    // The number of leading letters: one for most cards, two for some later series.
    var letters: usize = 0;
    while (letters < s.len and isAsciiUpper(s[letters])) letters += 1;
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    const shape = letters >= 1 and letters <= 2 and
        s.len == letters + 7 and
        isDigits(s[letters .. letters + 6]) and
        (isAsciiDigit(s[s.len - 1]) or s[s.len - 1] == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) return if (s.len >= 8 and s.len <= 9) .structure else .length;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. b[letters - 1] is the last
    // letter.
    var values: [8]i64 = undefined;
    values[0] = if (letters == 1) 36 else letterValue(s[0]);
    values[1] = letterValue(s[letters - 1]);
    // Then the six digits, giving eight values in all.
    _ = digitsOf(s[letters .. letters + 6], values[2..]);
    // The eight values are weighted 9 down to 2 from the left.
    const sum = weightedSum(&values, &.{ 9, 8, 7, 6, 5, 4, 3, 2 });
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    const n = 11 - @mod(sum, 11);
    const expected: u8 = switch (n) {
        11 => '0',
        10 => 'A',
        else => '0' + @as(u8, @intCast(n)),
    };
    // The computed character must equal the last character, else Checksum.
    if (expected == s[s.len - 1]) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    var n: usize = 0;
    for (stripSeparators(value, out)) |c| {
        if (c != '(' and c != ')') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}
// TESTS
test "checks_one_and_two_letter_prefixes" {
    try expect("A123456(3)", null);
    try expect("AB123402(A)", null);
    try expect("A123404(0)", null);
    try expect("ABC12345(6)", .structure);
    try expect("A123456(B)", .structure);
    try expect("A123456(4)", .checksum);
}
