// ==== italia-codice-fiscale
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

// Omocodia: when two people would get the same code, digits are replaced (from the right)
// by these letters, L standing for 0, M for 1, ... V for 9.
const omocodia = "LMNPQRSTUV";
// Month letters: A January, B February, C March, D April, E May, H June, L July,
// M August, P September, R October, S November, T December.
const months = "ABCDEHLMPRST";
// Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
// value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
// letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
// fixed by the decree that defines the code. Even positions use the plain value.
const odd_values = [26]i64{
    1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
};

/// A "numeric" position holds a digit or, after omocodia, its replacement letter.
fn numeric(c: u8) bool {
    return isAsciiDigit(c) or byteIn(c, omocodia);
}

/// Read a numeric position back as its digit, undoing any omocodia replacement. The
/// position is always below 10, so it always fits.
fn digit(c: u8) i64 {
    if (std.mem.indexOfScalar(u8, omocodia, c)) |i| return @intCast(i);
    return digitValue(c);
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Always sixteen characters (else Length).
    if (s.len != 16) return .length;
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    const shape = isUpper(s[0..6]) and
        numeric(s[6]) and
        numeric(s[7]) and
        isAsciiUpper(s[8]) and
        numeric(s[9]) and
        numeric(s[10]) and
        isAsciiUpper(s[11]) and
        numeric(s[12]) and numeric(s[13]) and numeric(s[14]) and
        isAsciiUpper(s[15]);
    if (!shape) return .structure;
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    const month = std.mem.indexOfScalar(u8, months, s[8]) orelse return .date;
    // Positions 10-11 are the day of birth.
    var day = digit(s[9]) * 10 + digit(s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) day -= 40;
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!isMonthDay(@as(i64, @intCast(month)) + 1, day)) return .date;
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    var sum: i64 = 0;
    for (s[0..15], 0..) |c, i| {
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        const value: u8 = if (isAsciiDigit(c)) c - '0' else c - 'A';
        sum += if (i % 2 == 0) odd_values[value] else value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    if (s[15] - 'A' == @mod(sum, 26)) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    var n: usize = 0;
    for (value) |c| {
        if (c != ' ') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}
// TESTS
test "covers_worked_cases" {
    try expect("RSSMRA62B25E205I", null);
    try expect("RSSMRA62B25E205Y", .checksum);
}

test "checks_female_day_and_omocodia" {
    try expect("RSSMRA85T50A562W", null);
    try expect("RSSMRA85T10A56NH", null);
    try expect("RSSMRA85G10A562S", .date);
    try expect("RSSMRA85B70A562S", .date);
    try expect("RSSMRA85T101562S", .structure);
}
