// ==== al-jazair-al-raqm-al-tarifi-al-watani
/// The longest compact form a valid value can have.
const max_compact_length: usize = 18;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return checkDigits(s, &.{18});
}
// TESTS
test "covers_worked_cases" {
    try expect("10900160123456001", .length);
}
// ==== al-kuwayt-al-raqm-al-madani
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A Civil ID number is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    var buf: [12]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (!(d[0] >= 2 and d[0] <= 3)) return .structure;
    // Map 2 to 1900 and 3 to 2000.
    const century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))) return .date;
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    const check = 11 - @mod(weightedSum(d, &.{ 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2 }), 11);
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if (check < 10 and check == d[11]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("29001150123", .length);
    try expect("190011501239", .structure);
    try expect("290013501239", .date);
    try expect("290011501238", .checksum);
    try expect("290011501247", null);
    try expect("000000000027", .structure);
}
// ==== al-urdun-al-raqm-al-watani
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, &.{10});
}
// TESTS
test "covers_worked_cases" {
    try expect("957101234", .length);
}
// ==== angola-bilhete-de-identidade
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) return .characters;
    // Nine digits, two characters and three digits make fourteen.
    if (s.len != 14) return .length;
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    if (isDigits(s[0..9]) and isDigits(s[11..])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("000000000LA00", .length);
    try expect("00000000ALA000", .structure);
    try expect("000000000LA00A", .structure);
    try expect("12345678901000", null);
}
// ==== azerbaycan-ferdi-identifikasiya-nomresi
/// The longest compact form a valid value can have.
const max_compact_length: usize = 7;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // A FIN is exactly seven characters.
    if (s.len != 7) return .length;
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    if (std.mem.indexOfScalar(u8, s, 'O') != null) return .structure;
    return null;
}
// TESTS
test "covers_worked_cases" {
    try expect("5VBK5V", .length);
    try expect("5VBK5VO", .structure);
    try expect("5VBK5V0", null);
}
// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A VOEN is ten digits.
    if (checkDigits(s, &.{10})) |e| return e;
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if (s[9] == '1' or s[9] == '2') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("140005742", .length);
    try expect("1400057423", .structure);
    try expect("1525855852", null);
}
// ==== bharat-ayushman-bharat-health-account-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, &.{14});
}
// TESTS
test "covers_worked_cases" {
    try expect("1234567890123", .length);
}
// ==== bharat-permanent-account-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // A PAN is exactly ten characters.
    if (s.len != 10) return .length;
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s[0..5]) and isDigits(s[5..9]) and isUpper(s[9..]))) return .structure;
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if (byteIn(s[3], "ABCFGHJLPT") and field(s[5..9]) != 0) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("ABCPE1234", .length);
    try expect("ABCPE12345", .structure);
    try expect("ABCXE1234F", .structure);
    try expect("ABCPE0000F", .structure);
    try expect("ABCCE1234F", null);
}
// ==== kenya-kra-personal-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // A KRA PIN is exactly eleven characters.
    if (s.len != 11) return .length;
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    if ((s[0] == 'A' or s[0] == 'P') and isDigits(s[1..10]) and isAsciiUpper(s[10])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("A12345678Z", .length);
    try expect("B123456789Z", .structure);
    try expect("A1234567890", .structure);
    try expect("P051234567Q", null);
}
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
// ==== libya-al-raqm-al-watani
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A national number is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' or s[0] == '2')) return .structure;
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    const year = field(s[1..5]);
    if (year >= 1900 and year <= 2099) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("11980001234", .length);
    try expect("319800012345", .structure);
    try expect("118800012345", .structure);
    try expect("220050012345", null);
}
// ==== mocambique-numero-unico-de-identificacao-tributaria
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A NUIT is nine digits.
    if (checkDigits(s, &.{9})) |e| return e;
    var buf: [9]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    const remainder = @mod(weightedSum(d, &.{ 8, 9, 4, 5, 6, 7, 8, 9 }), 11);
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    const check = if (remainder == 10) 1 else remainder;
    if (check == d[8]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("12345678", .length);
    try expect("123456784", .checksum);
    try expect("401626638", null);
    try expect("100000131", null);
    try expect("100000130", .checksum);
}
// ==== mongol-registriin-dugaar
/// The longest compact form a valid value can have: two two-byte letters and eight digits.
const max_compact_length: usize = 12;

// The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү. Every one of
// them is two bytes in UTF-8, so the table is read in steps of two bytes.
const mongol_letters = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";

/// True when the two bytes are the UTF-8 encoding of one of the Mongolian letters.
fn isMongolLetter(a: u8, b: u8) bool {
    var i: usize = 0;
    while (i + 1 < mongol_letters.len) : (i += 2) {
        if (mongol_letters[i] == a and mongol_letters[i + 1] == b) return true;
    }
    return false;
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Walk the characters: an ASCII digit is one byte and a Mongolian letter two. Any other
    // character, and any byte that is not valid UTF-8, is neither, so it fails here. The kind
    // of the first ten characters is kept (true for a letter) and all are counted.
    var kinds: [10]bool = undefined;
    var count: usize = 0;
    var i: usize = 0;
    while (i < s.len) {
        var is_letter = false;
        if (isAsciiDigit(s[i])) {
            i += 1;
        } else if (i + 1 < s.len and isMongolLetter(s[i], s[i + 1])) {
            is_letter = true;
            i += 2;
        } else {
            // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear;
            // anything else is Characters.
            return .characters;
        }
        if (count < kinds.len) kinds[count] = is_letter;
        count += 1;
    }
    // An empty value fails the character test too.
    if (count == 0) return .characters;
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (count != 10) return .length;
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    for (kinds, 0..) |k, j| {
        if (k != (j < 2)) return .structure;
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    const d = s[4..];
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    const m = field(d[2..4]);
    const year = if (m > 20) 2000 + field(d[0..2]) else 1900 + field(d[0..2]);
    const month = if (m > 20) m - 20 else m;
    // The birth date must be a real day, else Date. The control digit is not checked.
    if (isCalendarDate(year, month, field(d[4..6]))) return null;
    return .date;
}
// TESTS
test "covers_worked_cases" {
    try expect("УБ9001011", .length);
    try expect("У190010112", .structure);
    try expect("УБ90130112", .date);
    try expect("ӨҮ02270934", null);
    try expect("уб90010112", .characters);
    try expect("UB90010112", .characters);
}
// ==== pilipinas-philsys-card-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, &.{16});
}
// TESTS
test "covers_worked_cases" {
    try expect("123456789012", .length);
}
// ==== qatar-al-raqm-al-shakhsi
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A QID is eleven digits.
    if (checkDigits(s, &.{11})) |e| return e;
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if (s[0] == '2' or s[0] == '3') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("2856341234", .length);
    try expect("18563412345", .structure);
}
// ==== sakartvelo-piradi-nomeri
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, &.{11});
}
// TESTS
test "covers_worked_cases" {
    try expect("0100101234", .length);
}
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
// ==== senegal-numero-d-identification-national
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Thirteen digits, or fourteen with the differentiation index.
    if (checkDigits(s, &.{ 13, 14 })) |e| return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] == '1' or s[0] == '2') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("123419850123", .length);
    try expect("3234198501234", .structure);
    try expect("22341985012341", null);
}
// ==== uganda-national-identification-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 14;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return .characters;
    // A NIN is exactly fourteen characters.
    if (s.len != 14) return .length;
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if (isUpper(s[0..2]) and isDigits(s[2..10])) return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("CM90123456ABC", .length);
    try expect("C190123456ABCD", .structure);
    try expect("CM9012345AABCD", .structure);
    try expect("CF85012345678X", null);
}
// ==== zambia-national-registration-card-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A National Registration Card number is nine digits once the slashes are removed.
    if (checkDigits(s, &.{9})) |e| return e;
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    if (s[8] >= '1' and s[8] <= '3') return null;
    return .structure;
}
// TESTS
test "covers_worked_cases" {
    try expect("12345678", .length);
    try expect("123456/78/4", .structure);
    try expect("479974/11/3", null);
}
// ==== zimbabwe-national-registration-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

// The check letters in order of remainder, 0 to 22.
const check_letters = "ZABCDEFGHJKLMNPQRSTVWXY";

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) return .characters;
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if (!(s.len >= 11 and s.len <= 12)) return .length;
    const n = s.len;
    const letter = s[n - 3];
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(isDigits(s[0 .. n - 3]) and isAsciiUpper(letter) and isDigits(s[n - 2 ..]))) return .structure;
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    const index: usize = @intCast(modulo(s[0 .. n - 3], 23));
    if (check_letters[index] == letter) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("63123456B7", .length);
    try expect("63123456778", .structure);
    try expect("63-123456C78", .checksum);
    try expect("70-128273H70", null);
    try expect("70-1282730L70", null);
    try expect("08-123456S08", null);
}
