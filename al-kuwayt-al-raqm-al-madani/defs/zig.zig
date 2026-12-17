// ==== al-kuwayt-al-raqm-al-madani
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A Civil ID number is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    var buf: [12]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (!(d[0] >= 2 and d[0] <= 3)) return .structure;
    // Map 2 to 1900 and 3 to 2000.
    const century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))) return .date;
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    const check = 11 - @mod(weightedSum(d, &.{ 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2 }), 11);
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if (check < 10 and check == d[11]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("29001150123", .length);
    try expect("190011501239", .structure);
    try expect("290013501239", .date);
    try expect("290011501238", .checksum);
    try expect("290011501247", null);
    try expect("000000000027", .structure);
}
