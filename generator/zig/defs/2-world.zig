// ==== canada-social-insurance-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if (checkDigits(s, &.{9})) |e| return e;
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if (luhnValid(s)) return null;
    return .checksum;
}
// TESTS
test "checks_luhn_digit" {
    try expect("046 454 286", null);
    try expect("046 454 287", .checksum);
}

// ==== australia-tax-file-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if (checkDigits(s, &.{9})) |e| return e;
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    var buf: [9]i64 = undefined;
    if (@mod(weightedSum(digitsOf(s, &buf), &.{ 1, 4, 3, 7, 5, 8, 6, 9, 10 }), 11) == 0) return null;
    return .checksum;
}
// TESTS
test "checks_nine_digit_weights" {
    try expect("123 456 782", null);
    try expect("123 456 78", .length);
    try expect("123 456 783", .checksum);
}

// ==== bharat-aadhaar
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // An Aadhaar number is always twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s[0] == '0' or s[0] == '1') return .structure;
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    if (verhoeffValid(s)) return null;
    return .checksum;
}
// TESTS
test "rejects_a_leading_one_and_a_wrong_check" {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    try expect("1341 2341 2346", .structure);
    // The example number with its last digit changed fails the Verhoeff check.
    try expect("2341 2341 2345", .checksum);
}

// ==== chile-rol-unico-nacional
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    var shape = s.len != 0;
    if (shape) {
        for (s[0 .. s.len - 1]) |c| {
            if (!isAsciiDigit(c)) shape = false;
        }
        const last = s[s.len - 1];
        if (!isAsciiDigit(last) and last != 'K') shape = false;
    }
    // Any other character (a lower-case k included) is reported as Characters.
    if (!shape) return .characters;
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if (s.len < 2 or s.len > 9) return .length;
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    const body = s[0 .. s.len - 1];
    var sum: i64 = 0;
    for (0..body.len) |i| {
        sum += digitValue(body[body.len - 1 - i]) * (2 + @as(i64, @intCast(i % 6)));
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    const n = 11 - @mod(sum, 11);
    const expected: u8 = switch (n) {
        11 => '0',
        10 => 'K',
        else => '0' + @as(u8, @intCast(n)),
    };
    // The computed character must equal the last character as given, else Checksum.
    if (expected == s[s.len - 1]) return null;
    return .checksum;
}
// TESTS
test "checks_short_body_and_k_or_zero_check" {
    try expect("1-9", null);
    try expect("100008-K", null);
    try expect("100002-0", null);
    try expect("100008-k", .characters);
    try expect("12.345.678-0", .checksum);
}

// ==== uruguay-cedula-de-identidad
/// The longest compact form a valid value can have.
const max_compact_length: usize = 8;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    if (checkDigits(s, &.{ 7, 8 })) |e| return e;
    // The body is everything but the last (check) digit.
    const digits = s[0 .. s.len - 1];
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    var body: [7]i64 = @splat(0);
    const pad = 7 - digits.len;
    for (digits, 0..) |c, i| {
        body[pad + i] = digitValue(c);
    }
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    const check = @mod(10 - @mod(weightedSum(&body, &.{ 2, 9, 8, 7, 6, 3, 4 }), 10), 10);
    // Compare with the last digit as given; a mismatch is Checksum.
    if (check == number(s[s.len - 1 ..])) return null;
    return .checksum;
}
// TESTS
test "checks_six_and_seven_digit_bodies" {
    try expect("1.234.567-2", null);
    try expect("123.456-1", null);
    try expect("123.456-2", .checksum);
}

// ==== ecuador-cedula-de-identidad
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A cédula is exactly ten digits.
    if (checkDigits(s, &.{10})) |e| return e;
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    const province = field(s[0..2]);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 and province <= 24) or province == 30) or d[2] > 5) return .structure;
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    var sum: i64 = 0;
    for (d[0..9], 0..) |n, i| {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        const product = n * @as(i64, if (i % 2 == 0) 2 else 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += if (product > 9) product - 9 else product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    if (@mod(10 - @mod(sum, 10), 10) == d[9]) return null;
    return .checksum;
}
// TESTS
test "checks_province_abroad_and_person_digit" {
    try expect("1710034065", null);
    try expect("3010034068", null);
    try expect("2510034065", .structure);
    try expect("1760034065", .structure);
    try expect("1710034066", .checksum);
}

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

// ==== singapore-national-registration-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) return .characters;
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.len != 9) return .length;
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!byteIn(s[0], "STFG") or !isDigits(s[1..8]) or !isAsciiUpper(s[8])) return .structure;
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    const offset: i64 = if (s[0] == 'T' or s[0] == 'G') 4 else 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    var buf: [7]i64 = undefined;
    const sum = weightedSum(digitsOf(s[1..8], &buf), &.{ 2, 7, 6, 5, 4, 3, 2 }) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const table: []const u8 = if (s[0] == 'S' or s[0] == 'T') "JZIHGFEDCBA" else "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    if (table[@intCast(@mod(sum, 11))] == s[8]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("S1234567", .length);
    try expect("01234567D", .structure);
    try expect("F1234567D", .checksum);
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) return .characters;
    // One letter and nine digits: ten characters.
    if (s.len != 10) return .length;
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!isAsciiUpper(s[0]) or !byteIn(s[1], "1289") or !isDigits(s[1..])) return .structure;
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    const code: i64 = @as(i64, @intCast(std.mem.indexOfScalar(u8, letters, s[0]) orelse 0)) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s[1..], &buf);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const sum = @divTrunc(code, 10) + @mod(code, 10) * 9 + weightedSum(d, &.{ 8, 7, 6, 5, 4, 3, 2, 1 }) + d[8];
    // The total must be a multiple of 10, else Checksum.
    if (@mod(sum, 10) == 0) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0123456789", .structure);
    try expect("B123456789", .checksum);
}

// ==== nihon-kojin-bango
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // An Individual Number (My Number) is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    const weights = [_]i64{ 2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6 };
    var sum: i64 = 0;
    for (weights, 0..) |w, i| {
        sum += digitValue(s[10 - i]) * w;
    }
    const remainder = @mod(sum, 11);
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    const check = if (remainder <= 1) 0 else 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    if (check == number(s[11..])) return null;
    return .checksum;
}
// TESTS
test "checks_remainders_zero_and_one" {
    try expect("1234 5678 9018", null);
    try expect("100000000080", null);
    try expect("100000000030", null);
    try expect("1234 5678 9019", .checksum);
}

// ==== zhongguo-jumin-shenfenzheng-haoma
/// The longest compact form a valid value can have.
const max_compact_length: usize = 18;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    var shape = s.len != 0;
    if (shape) {
        for (s[0 .. s.len - 1]) |c| {
            if (!isAsciiDigit(c)) shape = false;
        }
        const last = s[s.len - 1];
        if (!isAsciiDigit(last) and last != 'X') shape = false;
    }
    if (!shape) return .characters;
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.len != 18) return .length;
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s[6..10]), field(s[10..12]), field(s[12..14]))) return .date;
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    const weights = [_]i64{ 7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2 };
    // The weighted sum modulo 11 selects the check character.
    var buf: [17]i64 = undefined;
    const index = @mod(weightedSum(digitsOf(s[0..17], &buf), &weights), 11);
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    if ("10X98765432"[@intCast(index)] == s[17]) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // The number has no separators to strip, so the value is used exactly as given.
    @memcpy(out[0..value.len], value);
    return out[0..value.len];
}
// TESTS
test "covers_worked_cases" {
    try expect("01010519491231002X", .checksum);
}

test "checks_check_x_and_leap_years" {
    try expect("11010519491231002X", null);
    try expect("110105200002290021", null);
    try expect("11010519000229002X", .date);
    try expect("11010519491231002x", .characters);
    try expect("110105491231002", .length);
}

// ==== yisrael-teudat-zehut
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // The full nine-digit form, including leading zeros, is required.
    if (checkDigits(s, &.{9})) |e| return e;
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    var total: i64 = 0;
    for (s, 0..) |c, i| {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        const product = digitValue(c) * @as(i64, if (i % 2 == 0) 1 else 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += if (product > 9) product - 9 else product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    if (@mod(total, 10) == 0) return null;
    return .checksum;
}
// TESTS
test "checks_nine_digits_and_luhn" {
    try expect("000000018", null);
    try expect("18", .length);
    try expect("000000019", .checksum);
}

// ==== iran-kod-e-melli
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A national code is ten digits (the first three identify the issuing office).
    if (checkDigits(s, &.{10})) |e| return e;
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    var same = true;
    for (s) |c| {
        if (c != s[0]) same = false;
    }
    if (same) return .structure;
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    const remainder = @mod(weightedSum(d, &.{ 10, 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    const check = if (remainder < 2) remainder else 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    if (check == d[9]) return null;
    return .checksum;
}
// TESTS
test "checks_repeated_digits_and_low_remainders" {
    try expect("0499370899", null);
    try expect("0499370090", null);
    try expect("0499370041", null);
    try expect("1111111111", .structure);
    try expect("0499370890", .checksum);
}

// ==== al-imarat-raqm-al-huwiyah
/// The longest compact form a valid value can have.
const max_compact_length: usize = 15;

fn validateCompact(s: []const u8) ?ErrorKind {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    if (checkDigits(s, &.{15})) |e| return e;
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (!startsWith(s, "784")) return .structure;
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    if (luhnValid(s)) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("084198012345678", .structure);
    try expect("784098012345678", .checksum);
}

// ==== hong-kong-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

/// Letter values: A is 10 through Z at 35.
fn letterValue(c: u8) i64 {
    return @as(i64, c) - 'A' + 10;
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) return .characters;
    // The number of leading letters: one for most cards, two for some later series.
    var letters: usize = 0;
    while (letters < s.len and isAsciiUpper(s[letters])) letters += 1;
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    const shape = letters >= 1 and letters <= 2 and
        s.len == letters + 7 and
        isDigits(s[letters .. letters + 6]) and
        (isAsciiDigit(s[s.len - 1]) or s[s.len - 1] == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) return if (s.len >= 8 and s.len <= 9) .structure else .length;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. b[letters - 1] is the last
    // letter.
    var values: [8]i64 = undefined;
    values[0] = if (letters == 1) 36 else letterValue(s[0]);
    values[1] = letterValue(s[letters - 1]);
    // Then the six digits, giving eight values in all.
    _ = digitsOf(s[letters .. letters + 6], values[2..]);
    // The eight values are weighted 9 down to 2 from the left.
    const sum = weightedSum(&values, &.{ 9, 8, 7, 6, 5, 4, 3, 2 });
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    const n = 11 - @mod(sum, 11);
    const expected: u8 = switch (n) {
        11 => '0',
        10 => 'A',
        else => '0' + @as(u8, @intCast(n)),
    };
    // The computed character must equal the last character, else Checksum.
    if (expected == s[s.len - 1]) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    var n: usize = 0;
    for (stripSeparators(value, out)) |c| {
        if (c != '(' and c != ')') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}
// TESTS
test "checks_one_and_two_letter_prefixes" {
    try expect("A123456(3)", null);
    try expect("AB123402(A)", null);
    try expect("A123404(0)", null);
    try expect("ABC12345(6)", .structure);
    try expect("A123456(B)", .structure);
    try expect("A123456(4)", .checksum);
}

// ==== prathet-thai-lek-prajam-tua-prachachon
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    if (checkDigits(s, &.{13})) |e| return e;
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first twelve digits are weighted 13 down to 2 from the left.
    const sum = weightedSum(d, &.{ 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2 });
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    if (@mod(11 - @mod(sum, 11), 10) == d[12]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0101700203514", .checksum);
}

// ==== australia-individual-healthcare-identifier
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

fn validateCompact(s: []const u8) ?ErrorKind {
    // An IHI is sixteen digits, in the same format as a card number.
    if (checkDigits(s, &.{16})) |e| return e;
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!startsWith(s, "800360")) return .structure;
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    if (luhnValid(s)) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("800360876543210", .length);
    try expect("0003608765432109", .structure);
    try expect("8003600765432109", .checksum);
}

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

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    if (checkDigits(s, &.{10})) |e| return e;
    // Signed integers, because the first weight is negative.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (zip stops after nine weights).
    const sum = weightedSum(d, &.{ -1, 5, 7, 9, 4, 6, 10, 5, 7 });
    // rem_euclid keeps the remainder in 0 to 10 even for a negative sum; then modulo 10 turns
    // 10 into 0. The result must equal the tenth digit, else Checksum.
    if (@mod(@mod(sum, 11), 10) == d[9]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("300632185", .length);
    try expect("0006321856", .checksum);
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Both the national ID and the iqama are ten digits.
    if (checkDigits(s, &.{10})) |e| return e;
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if (s[0] != '1' and s[0] != '2') return .structure;
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    if (luhnValid(s)) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0000000008", .structure);
    try expect("2000000008", .checksum);
}

// ==== malaysia-kad-pengenalan
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A MyKad number is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    if (isMonthDay(field(s[2..4]), field(s[4..6]))) return null;
    return .date;
}
// TESTS
test "checks_month_day_and_leap_day" {
    try expect("800101-14-5678", null);
    try expect("990229-14-5678", null);
    try expect("800230-14-5678", .date);
}

// ==== indonesia-nomor-induk-kependudukan
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A NIK is sixteen digits.
    if (checkDigits(s, &.{16})) |e| return e;
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (startsWith(s, "00")) return .structure;
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    var day = field(s[6..8]);
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    if (isMonthDay(field(s[8..10]), day)) return null;
    return .date;
}
// TESTS
test "covers_worked_cases" {
    try expect("0071014501800001", .structure);
}
