// ==== united-kingdom-national-insurance-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

/// A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
/// never used because they are easily misread.
fn firstOk(c: u8) bool {
    return isAsciiUpper(c) and !byteIn(c, "DFIQUV");
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.len != 9) return .length;
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    const shape = firstOk(s[0]) and
        firstOk(s[1]) and
        s[1] != 'O' and
        isDigits(s[2..8]) and
        (s[8] >= 'A' and s[8] <= 'D');
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape or oneOfStr(s[0..2], &.{ "BG", "GB", "KN", "NK", "NT", "TN", "ZZ" })) return .structure;
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
test "covers_prose_example" {
    try expect("AB123456A", null);
}
