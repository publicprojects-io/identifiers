// ==== peru-documento-nacional-de-identidad
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!isUpperAlnum(s)) return .characters;
    // Eight digits alone, or eight digits plus the check character.
    if (s.len != 8 and s.len != 9) return .length;
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!isDigits(s[0..8])) return .characters;
    // Without the optional check character there is nothing more to verify.
    if (s.len == 8) return null;
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    var buf: [8]i64 = undefined;
    const d = digitsOf(s[0..8], &buf);
    const r: usize = @intCast(@mod(weightedSum(d, &.{ 3, 2, 7, 6, 5, 4, 3, 2 }), 11));
    const chk = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if ("65432110987"[r] == chk or "KJIHGFEDCBA"[r] == chk) return null;
    return .checksum;
}
// TESTS
test "accepts_with_or_without_the_check_character" {
    // The bare eight-digit number has no check to fail.
    try expect("10117410", null);
    // The letter form of the check character is accepted (G pairs with digit 2).
    try expect("10117410-G", null);
    // A wrong check digit is rejected.
    try expect("10117410-3", .checksum);
}

test "covers_worked_cases" {
    try expect("1011741020", .length);
}
