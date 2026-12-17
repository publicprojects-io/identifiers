// ==== latvija-personas-kods
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (startsWith(s, "32")) return null;
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (d[6] > 2) return .structure;
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    const century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[4..6]), field(s[2..4]), field(s[0..2]))) return .date;
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    const sum = weightedSum(d, &.{ 1, 6, 3, 7, 9, 10, 5, 8, 4, 2 });
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    const check = @mod(@mod(1101 - sum, 11), 10);
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) return null;
    return .checksum;
}
// TESTS
test "checks_modern_prefix_and_legacy_century" {
    try expect("32009999999", null);
    try expect("290200-20017", null);
    try expect("290200-00017", .date);
    try expect("161175-39997", .structure);
    try expect("161175-19998", .checksum);
}
