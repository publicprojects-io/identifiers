// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A personal identification number (PIN) is fourteen digits.
    if (checkDigits(s, &.{14})) |e| return e;
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] == '1' or s[0] == '2')) return .structure;
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if (isCalendarDate(field(s[5..9]), field(s[3..5]), field(s[1..3]))) return null;
    return .date;
}
// TESTS
test "covers_worked_cases" {
    try expect("2150119901001", .length);
    try expect("01501199010012", .structure);
    try expect("23002199010012", .date);
    try expect("12902200050011", null);
}
