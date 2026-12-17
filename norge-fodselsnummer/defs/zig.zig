// ==== norge-fodselsnummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Positions 1-2 are the day and 3-4 the month of birth.
    var day = field(s[0..2]);
    var month = field(s[2..4]);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) day -= 40;
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) month -= 40;
    // Positions 5-6 are the year within the century.
    const yy = field(s[4..6]);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    const serial = field(s[6..9]);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    const century: i64 = if (serial < 500)
        1900
    else if (serial < 750 and yy >= 54)
        1800
    else if (serial >= 900 and yy >= 40)
        1900
    else if (yy < 40)
        2000
    else
        return .date;
    // The resulting full date must exist, leap years included (else Date).
    if (!isCalendarDate(century + yy, month, day)) return .date;
    // The first check digit (position 10) covers the nine date and individual digits.
    const k1 = k(d, &.{ 3, 7, 6, 1, 8, 9, 4, 5, 2 });
    // The second check digit (position 11) covers those nine plus the first check digit.
    const k2 = k(d, &.{ 5, 4, 3, 2, 7, 6, 5, 4, 3, 2 });
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 == d[9] and k2 == d[10] and k1 != 10 and k2 != 10) return null;
    return .checksum;
}

/// Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
/// written as 0. A result of 10 is kept as 10 so it can be rejected below.
fn k(d: []const i64, weights: []const i64) i64 {
    const n = 11 - @mod(weightedSum(d, weights), 11);
    return if (n == 11) 0 else n;
}
// TESTS
test "covers_worked_cases" {
    try expect("81010750160", .date);
    try expect("11010750160", .checksum);
}
