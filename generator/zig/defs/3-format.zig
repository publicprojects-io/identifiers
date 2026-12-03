// ==== aotearoa-national-health-index
/// The longest compact form a valid value can have.
const max_compact_length: usize = 7;

// The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
// A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
const letters = "ABCDEFGHJKLMNPQRSTUVWXYZ";

/// True when the byte is one of the 24 NHI letters (so I and O are rejected).
fn letter(c: u8) bool {
    return byteIn(c, letters);
}

/// Value of one character: a letter is its 1-based position in the NHI alphabet, a digit its
/// face value. Only letters and digits can reach here, so the fallback 0 is never used.
fn charValue(c: u8) i64 {
    if (std.mem.indexOfScalar(u8, letters, c)) |i| return @as(i64, @intCast(i)) + 1;
    return if (isAsciiDigit(c)) digitValue(c) else 0;
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Anything other than digits and upper-case letters is a Characters error.
    if (!isUpperAlnum(s)) return .characters;
    // Both formats are exactly seven characters long; anything else is a Length error.
    if (s.len != 7) return .length;
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if (!(letter(s[0]) and letter(s[1]) and letter(s[2]) and isDigits(s[3..5]))) return .structure;
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if (letter(s[5]) and letter(s[6])) return null;
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if (!isDigits(s[5..7])) return .structure;
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    var values: [6]i64 = undefined;
    for (s[0..6], 0..) |c, i| values[i] = charValue(c);
    const remainder = @mod(weightedSum(&values, &.{ 7, 6, 5, 4, 3, 2 }), 11);
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if (remainder == 0) return .checksum;
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    if (@mod(11 - remainder, 10) == digitValue(s[6])) return null;
    return .checksum;
}
// TESTS
test "checks_the_original_format" {
    // A valid original-format number whose check digit matches.
    try expect("ZZZ0024", null);
    // Another valid number with ordinary letters, from the published test range.
    try expect("ABC1235", null);
    // The same payload as a valid number with a wrong final digit fails the check.
    try expect("ZZZ0017", .checksum);
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    try expect("ZZI0016", .structure);
    // Lower-case letters are not accepted.
    try expect("zzz0016", .characters);
}
test "accepts_the_new_format_shape" {
    // AAANNAX: the new format is accepted on shape alone.
    try expect("ABC12DV", null);
    // A letter then a digit at the end fits neither format.
    try expect("ABC12D1", .structure);
    // The letter O is excluded from the alphabet in the new format too.
    try expect("ABC12OV", .structure);
}

test "covers_worked_cases" {
    try expect("ZZZ001", .length);
}
// ==== brasil-cartao-nacional-de-saude
/// The longest compact form a valid value can have.
const max_compact_length: usize = 15;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    if (checkDigits(s, &.{15})) |e| return e;
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if (!byteIn(s[0], "12789")) return .structure;
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    const weights = [_]i64{ 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1 };
    var buf: [15]i64 = undefined;
    const d = digitsOf(s, &buf);
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    if (@mod(weightedSum(d, &weights), 11) == 0) return null;
    return .checksum;
}
// TESTS
test "checks_the_weighted_sum" {
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    try expect("700000000000006", .checksum);
    // A leading 3 is not a card type that is issued.
    try expect("300000000000005", .structure);
}

test "covers_worked_cases" {
    try expect("70000000000000", .length);
}
// ==== cesko-cestovni-pas
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, &.{ 8, 9 });
}
// TESTS
test "covers_worked_cases" {
    try expect("1234567", .length);
}
// ==== kypros-national-passport-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!isUpperAlnum(s)) return .characters;
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    const ok = switch (s[0]) {
        'E' => s.len == 7,
        'K' => s.len == 9,
        else => return .structure,
    };
    // A known series letter with the other series' length (or any other length) is Length.
    if (!ok) return .length;
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    if (isDigits(s[1..])) return null;
    return .structure;
}
// TESTS
test "accepts_both_generations" {
    // An older E-series passport number of seven characters.
    try expect("E123456", null);
    // An E-series number with the K-series length is rejected on length.
    try expect("E12345678", .length);
    // X is not a passport series letter.
    try expect("X1234567", .structure);
}
// ==== ellada-dematerialised-securities-system
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, &.{10});
}
// TESTS
test "covers_worked_cases" {
    try expect("123456789", .length);
}
// ==== espana-tarjeta-sanitaria-individual
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) return .characters;
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (s.len >= 8 and s.len <= 16) return null;
    return .length;
}
// TESTS
test "covers_worked_cases" {
    try expect("00000000000000000000", .length);
}
// ==== eire-individual-health-identifier
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return checkDigits(s, &.{10});
}
// TESTS
test "covers_worked_cases" {
    try expect("123456789", .length);
}
// ==== liechtenstein-national-identity-card-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (lettersThenDigits(s, 2, 8) == null) return null;
    return lettersThenDigits(s, 2, 9);
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn lettersThenDigits(s: []const u8, letters: usize, digits: usize) ?ErrorKind {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return .characters;
    // The total length is fixed by the layout.
    if (s.len != letters + digits) return .length;
    // The prefix must be all letters and the rest all digits.
    if (isUpper(s[0..letters]) and isDigits(s[letters..])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("ID0221435860", .length);
    try expect("0D022143586", .structure);
}
// ==== liechtenstein-passport-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 6;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 1, 5);
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn lettersThenDigits(s: []const u8, letters: usize, digits: usize) ?ErrorKind {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return .characters;
    // The total length is fixed by the layout.
    if (s.len != letters + digits) return .length;
    // The prefix must be all letters and the rest all digits.
    if (isUpper(s[0..letters]) and isDigits(s[letters..])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("R0053", .length);
    try expect("000536", .structure);
}
// ==== portugal-passaporte
/// The longest compact form a valid value can have.
const max_compact_length: usize = 7;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 1, 6);
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn lettersThenDigits(s: []const u8, letters: usize, digits: usize) ?ErrorKind {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return .characters;
    // The total length is fixed by the layout.
    if (s.len != letters + digits) return .length;
    // The prefix must be all letters and the rest all digits.
    if (isUpper(s[0..letters]) and isDigits(s[letters..])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("C12345", .length);
    try expect("0123456", .structure);
}
// ==== romania-pasaport
/// The longest compact form a valid value can have.
const max_compact_length: usize = 8;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 6);
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn lettersThenDigits(s: []const u8, letters: usize, digits: usize) ?ErrorKind {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return .characters;
    // The total length is fixed by the layout.
    if (s.len != letters + digits) return .length;
    // The prefix must be all letters and the rest all digits.
    if (isUpper(s[0..letters]) and isDigits(s[letters..])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("AB12345", .length);
    try expect("0B123456", .structure);
}
// ==== slovensko-pas
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 7);
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn lettersThenDigits(s: []const u8, letters: usize, digits: usize) ?ErrorKind {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return .characters;
    // The total length is fixed by the layout.
    if (s.len != letters + digits) return .length;
    // The prefix must be all letters and the rest all digits.
    if (isUpper(s[0..letters]) and isDigits(s[letters..])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("AB123456", .length);
    try expect("0B1234567", .structure);
}
// ==== lietuva-pasas
/// The longest compact form a valid value can have.
const max_compact_length: usize = 8;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, &.{8});
}
// TESTS
test "covers_worked_cases" {
    try expect("1234567", .length);
}
// ==== malta-national-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 8;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!isUpperAlnum(s)) return .characters;
    // Seven digits plus one suffix letter make eight characters.
    if (s.len != 8) return .length;
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    if (isDigits(s[0..7]) and byteIn(s[7], "ABGHLMPZ")) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("0123456", .length);
    try expect("A123456M", .structure);
}
// ==== malta-passport-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 7;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, &.{7});
}
// TESTS
test "covers_worked_cases" {
    try expect("123456", .length);
}
// ==== nederland-paspoort-nummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Dutch passports and identity cards share one document-number layout.
    return dutchDocumentNumber(s);
}
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters
/// (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
/// (else `Structure`). No check digit is published, so none is applied.
fn dutchDocumentNumber(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // The document number is always nine characters.
    if (s.len != 9) return .length;
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const shape = isUpper(s[0..2]) and isAsciiDigit(s[8]) and std.mem.indexOfScalar(u8, s, 'O') == null;
    // Any deviation from that layout is a Structure error.
    if (shape) return null;
    return .structure;
}
// TESTS
test "rejects_the_letter_o" {
    // The letter O is never used in a document number.
    try expect("SPOCI2014", .structure);
    // The second character must be a letter, not a digit.
    try expect("S1ECI2014", .structure);
    // The last character must be a digit.
    try expect("SPECI201X", .structure);
}

test "covers_worked_cases" {
    try expect("SPECI201", .length);
}
// ==== nederland-identiteitskaart-nummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Identity cards use the same document-number layout as Dutch passports.
    return dutchDocumentNumber(s);
}
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters
/// (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
/// (else `Structure`). No check digit is published, so none is applied.
fn dutchDocumentNumber(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // The document number is always nine characters.
    if (s.len != 9) return .length;
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const shape = isUpper(s[0..2]) and isAsciiDigit(s[8]) and std.mem.indexOfScalar(u8, s, 'O') == null;
    // Any deviation from that layout is a Structure error.
    if (shape) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("IZR12345", .length);
    try expect("0ZR123456", .structure);
}
// ==== pilipinas-philhealth-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return checkDigits(s, &.{12});
}
// TESTS
test "covers_worked_cases" {
    try expect("12345678901", .length);
}
// ==== hanguk-jumin-deungnok-beonho
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters), thirteen of them (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    const century: i64 = switch (s[6]) {
        '9', '0' => 1800,
        '1', '2', '5', '6' => 1900,
        else => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (isCalendarDate(century + field(s[0..2]), field(s[2..4]), field(s[4..6]))) return null;
    return .date;
}
// TESTS
test "uses_the_century_digit" {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    try expect("000229-3000000", null);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    try expect("000229-1000000", .date);
}

test "covers_worked_cases" {
    try expect("800101123456", .length);
}
// ==== misr-al-raqm-al-qawmi
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    const governorates = [_]i64{
        1,  2,  3,  4,  11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
        33, 34, 35, 88,
    };
    // Digits only (else Characters), fourteen of them (else Length).
    if (checkDigits(s, &.{14})) |e| return e;
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    const century: i64 = switch (s[0]) {
        '2' => 1900,
        '3' => 2000,
        else => return .structure,
    };
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if (!isCalendarDate(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))) return .date;
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    if (oneOf(field(s[7..9]), &governorates)) return null;
    return .structure;
}
// TESTS
test "checks_century_date_and_governorate" {
    // Century digit 1 is not issued.
    try expect("19001011234567", .structure);
    // 30 February 1990 is not a real date.
    try expect("29002301234567", .date);
    // Governorate 99 does not exist.
    try expect("29001019934567", .structure);
}

test "covers_worked_cases" {
    try expect("2900101123456", .length);
}
// ==== viet-nam-can-cuoc-cong-dan
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, &.{12});
}
// TESTS
test "covers_worked_cases" {
    try expect("00108012345", .length);
}
// ==== pakistan-computerized-national-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters), thirteen of them (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (s[0] >= '1' and s[0] <= '7') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("352021234567", .length);
    try expect("0520212345671", .structure);
}
// ==== colombia-cedula-de-ciudadania
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return checkDigits(s, &.{ 6, 7, 8, 9, 10 });
}
// TESTS
test "covers_worked_cases" {
    try expect("10203040500", .length);
}
// ==== nigeria-national-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eleven digits. No check digit is applied because none is published.
    return checkDigits(s, &.{11});
}
// TESTS
test "covers_worked_cases" {
    try expect("1234567890", .length);
}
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
// ==== republica-dominicana-cedula-de-identidad-y-electoral
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return checkDigits(s, &.{11});
}
// PUBLIC
/// True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
/// not a rejection: a few early numbers fail it and are still valid.
///
/// ```zig
/// try std.testing.expect(luhnCheckPasses("001-1391820-5"));
/// ```
pub fn luhnCheckPasses(value: []const u8) bool {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return withCompact(value, bool, {}, struct {
        fn f(_: void, s: []const u8) bool {
            return luhnValid(s);
        }
    }.f);
}

test luhnCheckPasses {
    try std.testing.expect(luhnCheckPasses("001-1391820-5"));
}
// TESTS
test "luhn_is_advisory" {
    // A number failing Luhn is still accepted by validate.
    try expect("001-1391820-4", null);
    // The advisory check reports the Luhn failure.
    try std.testing.expect(!luhnCheckPasses("001-1391820-4"));
}

test "covers_worked_cases" {
    try expect("0011391820", .length);
}
// ==== costa-rica-cedula-de-identidad
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;
/// How many bytes the compact form can be longer than the input: the shortest dashed form
/// P-T-A (five bytes) is padded to nine digits.
const compact_growth: usize = 4;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    if (checkDigits(s, &.{ 9, 10 })) |e| return e;
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    var rest = s;
    if (s.len == 10) {
        if (s[0] != '0') return .structure;
        rest = s[1..];
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if (rest[0] == '0') return .structure;
    return null;
}

/// True when the code point is in the Unicode White_Space set, which is what Rust's str trim
/// removes.
fn isRustWhiteSpace(c: u32) bool {
    return (c >= 0x09 and c <= 0x0D) or c == 0x20 or c == 0x85 or c == 0xA0 or c == 0x1680 or
        (c >= 0x2000 and c <= 0x200A) or c == 0x2028 or c == 0x2029 or c == 0x202F or c == 0x205F or
        c == 0x3000;
}

/// A decoded UTF-8 character: its code point and its length in bytes.
const Decoded = struct { c: u32, n: usize };

/// The code point of the UTF-8 character that starts at byte `i` and its length in bytes. A
/// byte that does not start a well-formed character counts as one character that is not white
/// space (input from Rust is always UTF-8, so this only keeps other input safe).
fn decodeAt(s: []const u8, i: usize) Decoded {
    const b = s[i];
    var n: usize = 0;
    var c: u32 = 0;
    if (b < 0x80) {
        return .{ .c = b, .n = 1 };
    } else if (b & 0xE0 == 0xC0) {
        n = 2;
        c = b & 0x1F;
    } else if (b & 0xF0 == 0xE0) {
        n = 3;
        c = b & 0x0F;
    } else if (b & 0xF8 == 0xF0) {
        n = 4;
        c = b & 0x07;
    } else {
        return .{ .c = 0xFFFD, .n = 1 };
    }
    if (i + n > s.len) return .{ .c = 0xFFFD, .n = 1 };
    for (1..n) |k| {
        const next = s[i + k];
        if (next & 0xC0 != 0x80) return .{ .c = 0xFFFD, .n = 1 };
        c = (c << 6) | (next & 0x3F);
    }
    if ((n == 2 and c < 0x80) or (n == 3 and (c < 0x800 or (c >= 0xD800 and c <= 0xDFFF))) or
        (n == 4 and (c < 0x10000 or c > 0x10FFFF)))
    {
        return .{ .c = 0xFFFD, .n = 1 };
    }
    return .{ .c = c, .n = n };
}

/// The value with leading and trailing Unicode white space removed, as Rust's str trim.
fn rustTrim(text: []const u8) []const u8 {
    // Walk forwards over the characters; start is the first byte of the first non-space
    // character and end is just past the last one.
    var start: usize = text.len;
    var end: usize = 0;
    var i: usize = 0;
    while (i < text.len) {
        const ch = decodeAt(text, i);
        if (!isRustWhiteSpace(ch.c)) {
            if (start == text.len) start = i;
            end = i + ch.n;
        }
        i += ch.n;
    }
    return if (start < end) text[start..end] else text[0..0];
}

/// Writes `part` into `out` at `n`, left-padded with zeros to four digits; returns the new end.
fn padFour(part: []const u8, out: []u8, n: usize) usize {
    var at = n;
    for (part.len..4) |_| {
        out[at] = '0';
        at += 1;
    }
    for (part) |c| {
        out[at] = c;
        at += 1;
    }
    return at;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Trim white space as Rust's str trim does (the Unicode White_Space set), then split the
    // written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    const trimmed = rustTrim(value);
    var parts: [3][]const u8 = undefined;
    var count: usize = 0;
    var it = std.mem.splitScalar(u8, trimmed, '-');
    while (it.next()) |p| {
        if (count < 3) parts[count] = p;
        count += 1;
    }
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (count == 3 and isDigits(parts[0]) and isDigits(parts[1]) and isDigits(parts[2]) and
        parts[0].len == 1 and parts[1].len <= 4 and parts[2].len <= 4)
    {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        out[0] = parts[0][0];
        var n: usize = 1;
        n = padFour(parts[1], out, n);
        n = padFour(parts[2], out, n);
        return out[0..n];
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return stripSeparators(value, out);
}
// TESTS
test "reads_the_dashed_form" {
    // The dashed form with short parts is zero-padded to nine digits.
    try expectCompact("1-613-584", "106130584");
    // That padded form is then accepted.
    try expect("1-613-584", null);
    // The ten-digit form with a leading zero is accepted.
    try expect("0106130584", null);
    // After the leading zero is dropped, province 0 remains, which does not exist.
    try expect("0006130584", .structure);
    // Overlong UTF-8 sequences and ASCII controls are not White_Space and are rejected.
    try expect("\xc0\xa0" ++ "1-613-584", .characters);
    try expect("\xe0\x80\xa0" ++ "1-613-584", .characters);
    try expect("\xf0\x80\x80\xa0" ++ "1-613-584", .characters);
    try expect("\x1c" ++ "1-613-584", .characters);
}

test "covers_worked_cases" {
    try expect("10613058", .length);
}
// ==== guatemala-codigo-unico-de-identificacion
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    const municipalities = [_]i64{ 17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17 };
    // Digits only (else Characters), thirteen of them (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    const department = field(s[9..11]);
    const municipality = field(s[11..13]);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 or department > 22) return .structure;
    const count = municipalities[@intCast(department - 1)];
    // The municipality must be 01 up to that department's count, else Structure.
    if (municipality >= 1 and municipality <= count) return null;
    return .structure;
}
// TESTS
test "checks_department_and_municipality" {
    // Department 23 does not exist.
    try expect("2643138602301", .structure);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    try expect("2643138600118", .structure);
    // Municipality 17, the last one in department 01, is accepted.
    try expect("2643138600117", null);
}

test "covers_worked_cases" {
    try expect("264313860010", .length);
}
// ==== mauritius-national-identity-card-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

// The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
// Only the first 17 entries (0-9, A-G) can appear as a check character.
const alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";

/// Value of a character: its index in the alphabet (always found, since s is upper alnum).
fn charValue(c: u8) i64 {
    return @intCast(std.mem.indexOfScalar(u8, alphabet, c) orelse 0);
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if (s.len != 14) return .length;
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if (!isAsciiUpper(s[0]) or !isDigits(s[1..13])) return .structure;
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if (!isMonthDay(field(s[3..5]), field(s[1..3]))) return .date;
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    var sum: i64 = 0;
    for (s[0..13], 0..) |c, i| sum += charValue(c) * (14 - @as(i64, @intCast(i)));
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    const index: usize = @intCast(@mod(17 - @mod(sum, 17), 17));
    // The last character (position 13) must be the alphabet entry at index, else a Checksum
    // error.
    if (alphabet[index] == s[13]) return null;
    return .checksum;
}
// TESTS
test "checks_date_and_check_character" {
    // A wrong check character is rejected.
    try expect("J0101801234566", .checksum);
    // Day 32 is not a real day of the month.
    try expect("J3201801234565", .date);
}

test "covers_worked_cases" {
    try expect("J010180123456", .length);
    try expect("00101801234565", .structure);
}
// ==== ghana-card-personal-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if (!isUpperAlnum(s)) return .characters;
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if (s.len < 12 or s.len > 14) return .length;
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    if (isUpper(s[0..3]) and isDigits(s[3 .. s.len - 1])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("00000000000000000000", .length);
    try expect("0HA1234567891", .structure);
}
// ==== ityopya-fayda-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, &.{12});
}
// TESTS
test "covers_worked_cases" {
    try expect("12345678901", .length);
}
// ==== bangladesh-national-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 17;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    return checkDigits(s, &.{ 10, 13, 17 });
}
// TESTS
test "covers_worked_cases" {
    try expect("123456789", .length);
}
// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Digits only (else Characters), fourteen of them (else Length).
    if (checkDigits(s, &.{14})) |e| return e;
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (s[0] >= '1' and s[0] <= '6') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("3123456789012", .length);
    try expect("01234567890123", .structure);
}
// ==== sri-lanka-national-identity-card
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if (!isUpperAlnum(s)) return .characters;
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    const day: i64 = if (s.len == 10 and isDigits(s[0..9]) and (s[9] == 'V' or s[9] == 'X'))
        field(s[2..5])
    else if (s.len == 12 and isDigits(s))
        field(s[4..7])
    else if (s.len == 10 or s.len == 12)
        return .structure
    else
        return .length;
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    if ((day >= 1 and day <= 366) or (day >= 501 and day <= 866)) return null;
    return .date;
}
// TESTS
test "accepts_both_forms" {
    // The twelve-digit form issued since 2016.
    try expect("197419202757", null);
    // Day 399 falls between the male and female ranges.
    try expect("743992757V", .date);
    // The old form must end in V or X.
    try expect("742192757Q", .structure);
}

test "covers_worked_cases" {
    try expect("742192757", .length);
}
