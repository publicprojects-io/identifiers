// ==== romania-cod-numeric-personal
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0) return .structure;
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    const county = field(s[7..9]);
    if (!((county >= 1 and county <= 46) or county == 51 or county == 52)) return .structure;
    // Positions 4-5 are the month and 6-7 the day of birth.
    const month = field(s[3..5]);
    const day = field(s[5..7]);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    const century: ?i64 = switch (d[0]) {
        1, 2 => 1900,
        3, 4 => 1800,
        5, 6 => 2000,
        else => null,
    };
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    const date_ok = if (century) |c|
        isCalendarDate(c + field(s[1..3]), month, day)
    else
        isMonthDay(month, day);
    // An impossible date is reported as Date.
    if (!date_ok) return .date;
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    const remainder = @mod(weightedSum(d, &.{ 2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9 }), 11);
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    if ((if (remainder == 10) 1 else remainder) == d[12]) return null;
    return .checksum;
}
// TESTS
test "checks_counties_foreigners_and_remainder_ten" {
    try expect("5000229510010", null);
    try expect("7990229010012", null);
    try expect("1800101010041", null);
    try expect("0800101221144", .structure);
    try expect("1800101471144", .structure);
    try expect("3000229010010", .date);
    try expect("1800101221145", .checksum);
}
