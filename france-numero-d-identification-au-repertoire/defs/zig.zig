// ==== france-numero-d-identification-au-repertoire
/// The longest compact form a valid value can have.
const max_compact_length: usize = 15;

fn validateCompact(s: []const u8) ?ErrorKind {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (s.len == 0) return .characters;
    for (s) |c| {
        if (!(isAsciiDigit(c) or c == 'A' or c == 'B')) return .characters;
    }
    // Thirteen-character body plus a two-digit key.
    if (s.len != 15) return .length;
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const department = s[5..7];
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!isDigits(s[0..5]) or
        !(isDigits(department) or eql(department, "2A") or eql(department, "2B")) or
        !isDigits(s[7..]))
    {
        return .structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    var body: [13]u8 = undefined;
    @memcpy(&body, s[0..13]);
    if (eql(department, "2A")) {
        @memcpy(body[5..7], "19");
    } else if (eql(department, "2B")) {
        @memcpy(body[5..7], "18");
    }
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if (97 - modulo(&body, 97) == number(s[13..])) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("A55081416802538", .structure);
    try expect("055081416802538", .checksum);
}
