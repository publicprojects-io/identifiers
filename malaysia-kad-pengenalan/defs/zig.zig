// ==== malaysia-kad-pengenalan
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A MyKad number is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    if (isMonthDay(field(s[2..4]), field(s[4..6]))) return null;
    return .date;
}
// TESTS
test "checks_month_day_and_leap_day" {
    try expect("800101-14-5678", null);
    try expect("990229-14-5678", null);
    try expect("800230-14-5678", .date);
}
