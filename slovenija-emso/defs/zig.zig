// ==== slovenija-emso
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Positions 5-7 are the last three digits of the year of birth.
    const yyy = field(s[4..7]);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    const year = if (yyy < 100) 2000 + yyy else 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(year, field(s[2..4]), field(s[0..2]))) return .date;
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    const n = 11 - @mod(weightedSum(d, &.{ 7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2 }), 11);
    const check = if (n == 11) 0 else n;
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    if (check != 10 and check == d[12]) return null;
    return .checksum;
}
// TESTS
test "checks_millennium_year_and_unissued_ten" {
    try expect("2902000500004", null);
    try expect("0101006500030", null);
    try expect("0101006500090", .checksum);
    try expect("2902900500004", .date);
}
