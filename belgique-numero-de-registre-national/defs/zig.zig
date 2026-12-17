// ==== belgique-numero-de-registre-national
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    const month = field(s[2..4]);
    const day = field(s[4..6]);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 and !(month >= 20 and month <= 32) and !(month >= 40 and month <= 52)) return .date;
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) return .date;
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (field(s[6..9]) == 0) return .structure;
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    const check = number(s[9..]);
    const base = number(s[0..9]);
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check == 97 - @mod(base, 97) or check == 97 - @mod(2_000_000_000 + base, 97)) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("20.01.01-001.37", null);
}

test "checks_century_bis_months_and_serial" {
    try expect("00.01.01-001.05", null);
    try expect("85.27.30-033.71", null);
    try expect("85.47.30-033.17", null);
    try expect("85.00.00-001.38", null);
    try expect("85.13.01-001.00", .date);
    try expect("85.07.30-000.61", .structure);
    try expect("85.07.30-033.29", .checksum);
}
