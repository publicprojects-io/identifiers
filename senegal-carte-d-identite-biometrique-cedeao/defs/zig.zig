// ==== senegal-carte-d-identite-biometrique-cedeao
/// The longest compact form a valid value can have.
const max_compact_length: usize = 17;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A card number is seventeen digits.
    if (checkDigits(s, &.{17})) |e| return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' or s[0] == '2')) return .structure;
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if (isCalendarDate(field(s[3..7]), field(s[7..9]), field(s[9..11]))) return null;
    return .date;
}
// TESTS
test "covers_worked_cases" {
    try expect("1011980011512345", .length);
    try expect("30119800115123456", .structure);
    try expect("10119800230123456", .date);
    try expect("21420000229000011", null);
}
