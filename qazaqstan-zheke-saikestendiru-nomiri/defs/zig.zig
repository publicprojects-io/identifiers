// ==== qazaqstan-zheke-saikestendiru-nomiri
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // An IIN is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    var buf: [12]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 or d[6] > 6) return .structure;
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    const century = 1800 + @divTrunc(d[6] - 1, 2) * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!isCalendarDate(century + field(s[0..2]), field(s[2..4]), field(s[4..6]))) return .date;
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    var check = @mod(weightedSum(d, &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }), 11);
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10) {
        check = @mod(weightedSum(d, &.{ 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2 }), 11);
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    if (check != 10 and check == d[11]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("050101300016", .checksum);
}
