// ==== alba-community-health-index
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten of them (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!isMonthDay(field(s[2..4]), field(s[0..2]))) return .date;
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    const remainder = @mod(weightedSum(d, &.{ 10, 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    // 11 minus the remainder, with 11 written as 0.
    const check = if (remainder == 0) 0 else 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check == 10 or check != d[9]) return .checksum;
    // Date and check digit are both valid.
    return null;
}
// TESTS
test "rejects_wrong_check_and_bad_date" {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    try expect("0101801239", .checksum);
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    try expect("3201801238", .date);
    // Nine digits is one short of the required ten.
    try expect("010101001", .length);
}
