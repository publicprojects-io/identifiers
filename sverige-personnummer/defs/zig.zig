// ==== sverige-personnummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), ten or twelve of them (else Length).
    if (checkDigits(s, &.{ 10, 12 })) |e| return e;
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    const ten = if (s.len == 12) s[2..] else s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    const mm = field(ten[2..4]);
    var dd = field(ten[4..6]);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) dd -= 60;
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    const date_ok = if (s.len == 12)
        isCalendarDate(field(s[0..4]), mm, dd)
    else
        (mm >= 1 and mm <= 12 and dd >= 1 and dd <= 31);
    // An impossible date is reported as Date.
    if (!date_ok) return .date;
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    if (luhnValid(ten)) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    var n: usize = 0;
    for (value) |c| {
        if (c != ' ' and c != '.' and c != '-' and c != '/' and c != '+') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}
// TESTS
test "checks_plus_coordination_and_leap_years" {
    try expect("811218+9876", null);
    try expect("811278-9873", null);
    try expect("20000229-2399", null);
    try expect("19000229-2399", .date);
    try expect("19811218-9877", .checksum);
}
