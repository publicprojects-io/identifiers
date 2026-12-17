// ==== luxembourg-matricule
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!isCalendarDate(field(s[0..4]), field(s[4..6]), field(s[6..8]))) return .date;
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    const luhn = luhnValid(s[0..12]);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    var tmp: [12]u8 = undefined;
    @memcpy(tmp[0..11], s[0..11]);
    tmp[11] = s[12];
    const verhoeff = verhoeffValid(&tmp);
    // Both check digits must hold; either failing is Checksum.
    if (luhn and verhoeff) return null;
    return .checksum;
}
// TESTS
test "rejects_each_check_digit" {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    try expect("1893120105742", .checksum);
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    try expect("1893120105733", .checksum);
    // Month 13 does not exist, so the date rule fires before either check digit.
    try expect("1893130105732", .date);
}

test "covers_worked_cases" {
    try expect("189312010573", .length);
}
