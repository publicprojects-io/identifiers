// ==== mexico-clave-unica-de-registro-de-poblacion
/// The longest compact form a valid value can have.
const max_compact_length: usize = 18;

/// The value of a CURP character in the checksum alphabet (see validateCompact).
fn curpValue(c: u8) i64 {
    if (isAsciiDigit(c)) return digitValue(c);
    if (c >= 'A' and c <= 'N') return @as(i64, c) - 'A' + 10;
    return @as(i64, c) - 'A' + 11;
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters. Ñ is the two bytes C3 91 in UTF-8.
    if (s.len == 0) return .characters;
    var i: usize = 0;
    while (i < s.len) : (i += 1) {
        if (isAsciiDigit(s[i]) or isAsciiUpper(s[i])) continue;
        if (i + 1 < s.len and s[i] == 0xC3 and s[i + 1] == 0x91) {
            i += 1;
            continue;
        }
        return .characters;
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (charCount(s) != 18) return .length;
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if (!isAscii(s)) return .structure;
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    const shape = isUpper(s[0..4]) and
        isDigits(s[4..10]) and
        byteIn(s[10], "HMX") and
        isUpper(s[11..16]) and
        isUpperAlnum(s[16..17]) and
        isAsciiDigit(s[17]);
    // A character of the right kind in the wrong place is Structure.
    if (!shape) return .structure;
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!isMonthDay(field(s[6..8]), field(s[8..10]))) return .date;
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    var sum: i64 = 0;
    for (s[0..17], 0..) |c, k| {
        sum += curpValue(c) * (18 - @as(i64, @intCast(k)));
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    if (@mod(10 - @mod(sum, 10), 10) == digitValue(s[17])) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // A CURP has no separators to strip, so the value is used exactly as given.
    @memcpy(out[0..value.len], value);
    return out[0..value.len];
}
// TESTS
test "covers_worked_cases" {
    try expect("GODE561231HDFRRN0", .length);
    try expect("0ODE561231HDFRRN00", .structure);
    try expect("GODE560231HDFRRN00", .date);
    try expect("AODE561231HDFRRN00", .checksum);
}

test "checks_sex_letter_and_enye" {
    try expect("GODE560229XDFRRN04", null);
    try expect("GODE561231ÑDFRRN00", .structure);
    try expect("GODE561231ZDFRRN00", .structure);
}
