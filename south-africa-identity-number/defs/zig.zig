// ==== south-africa-identity-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A South African ID number is thirteen digits.
    if (checkDigits(s, &.{13})) |e| return e;
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!isMonthDay(field(s[2..4]), field(s[4..6]))) return .date;
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] != '0' and s[10] != '1') return .structure;
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    if (luhnValid(s)) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("8001015009287", .structure);
}
