// ==== argentina-codigo-unico-de-identificacion-laboral
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!oneOfStr(s[0..2], &.{ "20", "23", "24", "27", "30", "33", "34" })) return .structure;
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    const n = 11 - @mod(weightedSum(d, &.{ 5, 4, 3, 2, 7, 6, 5, 4, 3, 2 }), 11);
    const check = if (n == 11) 0 else n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    if (check != 10 and check == d[10]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("2012345678", .length);
    try expect("00123456786", .structure);
    try expect("30123456786", .checksum);
}
