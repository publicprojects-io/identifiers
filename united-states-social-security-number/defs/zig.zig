// ==== united-states-social-security-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // An SSN is nine digits.
    if (checkDigits(s, &.{9})) |e| return e;
    // Digits 1-3 are the area number.
    const area = field(s[0..3]);
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 or area == 666 or area >= 900 or eql(s[3..5], "00") or eql(s[5..], "0000")) return .structure;
    return null;
}
// TESTS
test "checks_excluded_area_group_and_serial" {
    try expect("123-45-6789", null);
    try expect("000-45-6789", .structure);
    try expect("666-45-6789", .structure);
    try expect("900-45-6789", .structure);
    try expect("123-00-6789", .structure);
    try expect("123-45-0000", .structure);
}
