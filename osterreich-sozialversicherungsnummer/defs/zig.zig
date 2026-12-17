// ==== osterreich-sozialversicherungsnummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Serial numbers never start with 0 (Structure).
    if (d[0] == 0) return .structure;
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!isMonthDay(field(s[6..8]), field(s[4..6]))) return .date;
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    const remainder = @mod(weightedSum(d, &.{ 3, 7, 9, 0, 5, 8, 4, 2, 1, 6 }), 11);
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    if (remainder != 10 and remainder == d[3]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0237010180", .structure);
}
