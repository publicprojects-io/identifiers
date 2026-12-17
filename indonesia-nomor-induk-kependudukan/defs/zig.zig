// ==== indonesia-nomor-induk-kependudukan
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A NIK is sixteen digits.
    if (checkDigits(s, &.{16})) |e| return e;
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (startsWith(s, "00")) return .structure;
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    var day = field(s[6..8]);
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    if (isMonthDay(field(s[8..10]), day)) return null;
    return .date;
}
// TESTS
test "covers_worked_cases" {
    try expect("0071014501800001", .structure);
}
