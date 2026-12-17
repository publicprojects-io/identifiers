// ==== hanguk-jumin-deungnok-beonho
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters), thirteen of them (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    const century: i64 = switch (s[6]) {
        '9', '0' => 1800,
        '1', '2', '5', '6' => 1900,
        else => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (isCalendarDate(century + field(s[0..2]), field(s[2..4]), field(s[4..6]))) return null;
    return .date;
}
// TESTS
test "uses_the_century_digit" {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    try expect("000229-3000000", null);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    try expect("000229-1000000", .date);
}

test "covers_worked_cases" {
    try expect("800101123456", .length);
}
