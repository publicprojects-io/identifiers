// ==== nhs-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    const remainder = @mod(weightedSum(d, &.{ 10, 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    const check = if (remainder == 0) 0 else 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if (check == 10 or check != d[9]) return .checksum;
    // All rules passed.
    return null;
}
// TESTS
test "rejects_a_wrong_check_digit" {
    // The last digit is one more than the check digit.
    try expect("9434765918", .checksum);
    // A valid number.
    try expect("9434765919", null);
}

test "checks_modulus11_and_unissued_ten" {
    try expect("9434765080", null);
    try expect("9434765030", .checksum);
    try expect("9434765918", .checksum);
}

// ==== alba-community-health-index
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten of them (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!isMonthDay(field(s[2..4]), field(s[0..2]))) return .date;
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    const remainder = @mod(weightedSum(d, &.{ 10, 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    // 11 minus the remainder, with 11 written as 0.
    const check = if (remainder == 0) 0 else 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check == 10 or check != d[9]) return .checksum;
    // Date and check digit are both valid.
    return null;
}
// TESTS
test "rejects_wrong_check_and_bad_date" {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    try expect("0101801239", .checksum);
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    try expect("3201801238", .date);
    // Nine digits is one short of the required ten.
    try expect("010101001", .length);
}

// ==== belgique-numero-de-registre-national
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    const month = field(s[2..4]);
    const day = field(s[4..6]);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 and !(month >= 20 and month <= 32) and !(month >= 40 and month <= 52)) return .date;
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) return .date;
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (field(s[6..9]) == 0) return .structure;
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    const check = number(s[9..]);
    const base = number(s[0..9]);
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check == 97 - @mod(base, 97) or check == 97 - @mod(2_000_000_000 + base, 97)) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("20.01.01-001.37", null);
}

test "checks_century_bis_months_and_serial" {
    try expect("00.01.01-001.05", null);
    try expect("85.27.30-033.71", null);
    try expect("85.47.30-033.17", null);
    try expect("85.00.00-001.38", null);
    try expect("85.13.01-001.00", .date);
    try expect("85.07.30-000.61", .structure);
    try expect("85.07.30-033.29", .checksum);
}

// ==== sverige-personnummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), ten or twelve of them (else Length).
    if (checkDigits(s, &.{ 10, 12 })) |e| return e;
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    const ten = if (s.len == 12) s[2..] else s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    const mm = field(ten[2..4]);
    var dd = field(ten[4..6]);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) dd -= 60;
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    const date_ok = if (s.len == 12)
        isCalendarDate(field(s[0..4]), mm, dd)
    else
        (mm >= 1 and mm <= 12 and dd >= 1 and dd <= 31);
    // An impossible date is reported as Date.
    if (!date_ok) return .date;
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    if (luhnValid(ten)) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    var n: usize = 0;
    for (value) |c| {
        if (c != ' ' and c != '.' and c != '-' and c != '/' and c != '+') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}
// TESTS
test "checks_plus_coordination_and_leap_years" {
    try expect("811218+9876", null);
    try expect("811278-9873", null);
    try expect("20000229-2399", null);
    try expect("19000229-2399", .date);
    try expect("19811218-9877", .checksum);
}

// ==== polska-pesel
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Positions 1-2 are the year within the century.
    const yy = field(s[0..2]);
    // Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    const month_field = field(s[2..4]);
    // Positions 5-6 are the day.
    const dd = field(s[4..6]);
    // Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    // 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    // encode any century, so it is a Date error.
    const century: i64 = switch (@divTrunc(month_field, 20)) {
        0 => 1900,
        1 => 2000,
        2 => 2100,
        3 => 2200,
        4 => 1800,
        else => return .date,
    };
    // With the century known, the real month is the remainder and the full date must exist
    // (leap years included); otherwise Date.
    if (!isCalendarDate(century + yy, @mod(month_field, 20), dd)) return .date;
    // Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    // weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    const check = @mod(10 - @mod(weightedSum(d, &.{ 1, 3, 7, 9, 1, 3, 7, 9, 1, 3 }), 10), 10);
    // The eleventh digit must equal it; otherwise Checksum.
    if (check == d[10]) return null;
    return .checksum;
}
// TESTS
test "checks_century_offsets_and_leap_years" {
    try expect("99810100006", null);
    try expect("00222900009", null);
    try expect("00610100006", null);
    try expect("00422900009", .date);
    try expect("44051401358", .checksum);
}

// ==== schweiz-ahv-nummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!startsWith(s, "756")) return .structure;
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    var sum: i64 = 0;
    for (d[0..12], 0..) |n, i| {
        sum += n * @as(i64, if (i % 2 == 0) 1 else 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    if (@mod(10 - @mod(sum, 10), 10) == d[12]) return null;
    return .checksum;
}
// TESTS
test "checks_country_prefix_and_ean13" {
    try expect("756.9217.0706.00", null);
    try expect("755.9217.0769.85", .structure);
    try expect("756.9217.0769.84", .checksum);
}

// ==== france-numero-d-identification-au-repertoire
/// The longest compact form a valid value can have.
const max_compact_length: usize = 15;

fn validateCompact(s: []const u8) ?ErrorKind {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (s.len == 0) return .characters;
    for (s) |c| {
        if (!(isAsciiDigit(c) or c == 'A' or c == 'B')) return .characters;
    }
    // Thirteen-character body plus a two-digit key.
    if (s.len != 15) return .length;
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const department = s[5..7];
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!isDigits(s[0..5]) or
        !(isDigits(department) or eql(department, "2A") or eql(department, "2B")) or
        !isDigits(s[7..]))
    {
        return .structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    var body: [13]u8 = undefined;
    @memcpy(&body, s[0..13]);
    if (eql(department, "2A")) {
        @memcpy(body[5..7], "19");
    } else if (eql(department, "2B")) {
        @memcpy(body[5..7], "18");
    }
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if (97 - modulo(&body, 97) == number(s[13..])) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("A55081416802538", .structure);
    try expect("055081416802538", .checksum);
}

// ==== turkiye-tc-kimlik-numarasi
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Numbers are never issued with a leading zero (Structure).
    if (s[0] == '0') return .structure;
    // Signed digit values, because the first check subtracts and can go negative.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    const odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    const even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if (@mod(odd * 7 - even, 10) != d[9]) return .checksum;
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    var sum: i64 = 0;
    for (d[0..10]) |n| sum += n;
    if (@mod(sum, 10) == d[10]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("00000000146", .structure);
    try expect("20000000146", .checksum);
}

// ==== bulgaria-edinen-grazhdanski-nomer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Positions 1-2 are the year within the century.
    const yy = field(s[0..2]);
    // Positions 3-4 are the month plus a century offset.
    const month_field = field(s[2..4]);
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    var century: i64 = 1900;
    var month = month_field;
    if (month_field > 40) {
        century = 2000;
        month = month_field - 40;
    } else if (month_field > 20) {
        century = 1800;
        month = month_field - 20;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!isCalendarDate(century + yy, month, field(s[4..6]))) return .date;
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    const check = @mod(@mod(weightedSum(d, &.{ 2, 4, 8, 5, 10, 9, 7, 3, 6 }), 11), 10);
    // The tenth digit must match; otherwise Checksum.
    if (check == d[9]) return null;
    return .checksum;
}
// TESTS
test "checks_century_months_and_remainder_ten" {
    try expect("9921010012", null);
    try expect("0042290016", null);
    try expect("7501010010", null);
    try expect("0022290016", .date);
    try expect("7523169264", .checksum);
}

// ==== norge-fodselsnummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Positions 1-2 are the day and 3-4 the month of birth.
    var day = field(s[0..2]);
    var month = field(s[2..4]);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) day -= 40;
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) month -= 40;
    // Positions 5-6 are the year within the century.
    const yy = field(s[4..6]);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    const serial = field(s[6..9]);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    const century: i64 = if (serial < 500)
        1900
    else if (serial < 750 and yy >= 54)
        1800
    else if (serial >= 900 and yy >= 40)
        1900
    else if (yy < 40)
        2000
    else
        return .date;
    // The resulting full date must exist, leap years included (else Date).
    if (!isCalendarDate(century + yy, month, day)) return .date;
    // The first check digit (position 10) covers the nine date and individual digits.
    const k1 = k(d, &.{ 3, 7, 6, 1, 8, 9, 4, 5, 2 });
    // The second check digit (position 11) covers those nine plus the first check digit.
    const k2 = k(d, &.{ 5, 4, 3, 2, 7, 6, 5, 4, 3, 2 });
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 == d[9] and k2 == d[10] and k1 != 10 and k2 != 10) return null;
    return .checksum;
}

/// Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
/// written as 0. A result of 10 is kept as 10 so it can be rejected below.
fn k(d: []const i64, weights: []const i64) i64 {
    const n = 11 - @mod(weightedSum(d, weights), 11);
    return if (n == 11) 0 else n;
}
// TESTS
test "covers_worked_cases" {
    try expect("81010750160", .date);
    try expect("11010750160", .checksum);
}

// ==== eesti-isikukood
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if (!(d[0] >= 1 and d[0] <= 8)) return .structure;
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    const century = 1800 + @divTrunc(d[0] - 1, 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))) return .date;
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    if (balticCheck(d) == d[10]) return null;
    return .checksum;
}

/// The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
/// with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
/// second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
fn balticCheck(d: []const i64) i64 {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    var chk = @mod(weightedSum(d, &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 1 }), 11);
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (chk == 10) {
        chk = @mod(weightedSum(d, &.{ 3, 4, 5, 6, 7, 8, 9, 1, 2, 3 }), 11);
        // If the second pass also gives 10, the check digit is defined as 0.
        if (chk == 10) chk = 0;
    }
    // The resulting single digit, 0 to 9.
    return chk;
}
// TESTS
test "checks_two_pass_modulus11_and_century" {
    try expect("50002290013", null);
    try expect("37605030064", null);
    try expect("30001010060", null);
    try expect("97605030299", .structure);
    try expect("10002290013", .date);
    try expect("37605030290", .checksum);
}

// ==== rodne-cislo
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    if (checkDigits(s, &.{ 9, 10 })) |e| return e;
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    const yy = field(s[0..2]);
    var month = field(s[2..4]);
    const day = field(s[4..6]);
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (s.len == 9 and yy >= 54) return .structure;
    // Women have 50 added to the month; remove it.
    if (month > 50) month -= 50;
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20) month -= 20;
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    const year = if (s.len == 10 and yy < 54) 2000 + yy else 1900 + yy;
    // The full date must exist in that year (else Date).
    if (!isCalendarDate(year, month, day)) return .date;
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (s.len == 9) return null;
    // Positions 1-9 and the check digit in position 10.
    const first9 = number(s[0..9]);
    const chk = number(s[9..]);
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (@mod(number(s), 11) == 0 or (@mod(first9, 11) == 10 and chk == 0)) return null;
    return .checksum;
}
// TESTS
test "checks_nine_digit_overflow_month_and_mod11" {
    try expect("530101/123", null);
    try expect("540101/123", .structure);
    try expect("047101/0012", null);
    try expect("800101/0040", null);
    try expect("010229/0016", .date);
    try expect("736028/5164", .checksum);
}

// ==== magyarorszag-taj-szam
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly nine (else Length).
    if (checkDigits(s, &.{9})) |e| return e;
    // Digit values: d[0..8] the serial, d[8] the check digit.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if (@mod(weightedSum(d, &.{ 3, 7, 3, 7, 3, 7, 3, 7 }), 10) == d[8]) return null;
    return .checksum;
}
// TESTS
test "checks_alternating_three_seven_weights" {
    try expect("111 111 110", null);
    try expect("123 456 788", null);
    try expect("111 111 111", .checksum);
}

// ==== rossiya-snils
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    var buf: [11]i64 = undefined;
    const sum = weightedSum(digitsOf(s, &buf), &.{ 9, 8, 7, 6, 5, 4, 3, 2, 1 });
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    const check = if (sum < 100)
        sum
    else if (@mod(sum, 101) == 100)
        0
    else
        @mod(sum, 101);
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if (check == number(s[9..])) return null;
    return .checksum;
}
// TESTS
test "checks_hundred_and_hundred_one_thresholds" {
    try expect("112-233-445 95", null);
    try expect("22222207800", null);
    try expect("22222207900", null);
    try expect("99999999093", null);
    try expect("22222207801", .checksum);
}

// ==== suomi-henkilotunnus
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Work on bytes so single positions can be matched directly.
    // Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
    // sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
    // digits (individual number); position 11 a digit or upper-case check character.
    const shape = isAscii(s) and
        s.len == 11 and
        isDigits(s[0..6]) and
        (s[6] == '+' or s[6] == '-' or (s[6] >= 'A' and s[6] <= 'F') or (s[6] >= 'U' and s[6] <= 'Y')) and
        isDigits(s[7..10]) and
        (isAsciiDigit(s[10]) or isAsciiUpper(s[10]));
    // A string of the right length (in characters) has a wrong character somewhere, so it is
    // reported as Characters; any other length is Length.
    if (!shape) return if (charCount(s) == 11) .characters else .length;
    // The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    const century: i64 = switch (s[6]) {
        '+' => 1800,
        'A'...'F' => 2000,
        else => 1900,
    };
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[4..6]), field(s[2..4]), field(s[0..2]))) return .date;
    // Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    // even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    const serial = field(s[7..10]);
    if (!(serial >= 2 and serial <= 899)) return .structure;
    // The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    // sign left out.
    var nine: [9]u8 = undefined;
    @memcpy(nine[0..6], s[0..6]);
    @memcpy(nine[6..9], s[7..10]);
    const n = number(&nine);
    // The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    // are left out because they are easily confused with other characters.
    const table = "0123456789ABCDEFHJKLMNPRSTUVWXY";
    // The remainder modulo 31 picks the character (it is always below 31, so the
    // conversion to an index always fits).
    const index: usize = @intCast(@mod(n, 31));
    // Position 11 must be that character; otherwise Checksum.
    if (table[index] == s[10]) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    var n: usize = 0;
    for (value) |c| {
        if (c != ' ') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}
// TESTS
test "covers_prose_example" {
    try expect("311280-888Y", null);
}

test "checks_century_signs_serial_and_leap_year" {
    try expect("131052+308T", null);
    try expect("131052U308T", null);
    try expect("290200A002C", null);
    try expect("290200+002C", .date);
    try expect("131052-001B", .structure);
    try expect("131052-900T", .structure);
    try expect("131052-308A", .checksum);
}

// ==== italia-codice-fiscale
/// The longest compact form a valid value can have.
const max_compact_length: usize = 16;

// Omocodia: when two people would get the same code, digits are replaced (from the right)
// by these letters, L standing for 0, M for 1, ... V for 9.
const omocodia = "LMNPQRSTUV";
// Month letters: A January, B February, C March, D April, E May, H June, L July,
// M August, P September, R October, S November, T December.
const months = "ABCDEHLMPRST";
// Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
// value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
// letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
// fixed by the decree that defines the code. Even positions use the plain value.
const odd_values = [26]i64{
    1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
};

/// A "numeric" position holds a digit or, after omocodia, its replacement letter.
fn numeric(c: u8) bool {
    return isAsciiDigit(c) or byteIn(c, omocodia);
}

/// Read a numeric position back as its digit, undoing any omocodia replacement. The
/// position is always below 10, so it always fits.
fn digit(c: u8) i64 {
    if (std.mem.indexOfScalar(u8, omocodia, c)) |i| return @intCast(i);
    return digitValue(c);
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Always sixteen characters (else Length).
    if (s.len != 16) return .length;
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    const shape = isUpper(s[0..6]) and
        numeric(s[6]) and
        numeric(s[7]) and
        isAsciiUpper(s[8]) and
        numeric(s[9]) and
        numeric(s[10]) and
        isAsciiUpper(s[11]) and
        numeric(s[12]) and numeric(s[13]) and numeric(s[14]) and
        isAsciiUpper(s[15]);
    if (!shape) return .structure;
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    const month = std.mem.indexOfScalar(u8, months, s[8]) orelse return .date;
    // Positions 10-11 are the day of birth.
    var day = digit(s[9]) * 10 + digit(s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) day -= 40;
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!isMonthDay(@as(i64, @intCast(month)) + 1, day)) return .date;
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    var sum: i64 = 0;
    for (s[0..15], 0..) |c, i| {
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        const value: u8 = if (isAsciiDigit(c)) c - '0' else c - 'A';
        sum += if (i % 2 == 0) odd_values[value] else value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    if (s[15] - 'A' == @mod(sum, 26)) return null;
    return .checksum;
}

fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    var n: usize = 0;
    for (value) |c| {
        if (c != ' ') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}
// TESTS
test "covers_worked_cases" {
    try expect("RSSMRA62B25E205I", null);
    try expect("RSSMRA62B25E205Y", .checksum);
}

test "checks_female_day_and_omocodia" {
    try expect("RSSMRA85T50A562W", null);
    try expect("RSSMRA85T10A56NH", null);
    try expect("RSSMRA85G10A562S", .date);
    try expect("RSSMRA85B70A562S", .date);
    try expect("RSSMRA85T101562S", .structure);
}

// ==== portugal-numero-de-identificacao-fiscal
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly nine (else Length).
    if (checkDigits(s, &.{9})) |e| return e;
    // Digit values: d[0..8] the number, d[8] the check digit.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    const check = 11 - @mod(weightedSum(d, &.{ 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    if ((if (check >= 10) 0 else check) == d[8]) return null;
    return .checksum;
}
// TESTS
test "checks_ten_and_eleven_map_to_zero" {
    try expect("123456789", null);
    try expect("200000080", null);
    try expect("200000020", null);
    try expect("123456780", .checksum);
}

// ==== latvija-personas-kods
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (startsWith(s, "32")) return null;
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (d[6] > 2) return .structure;
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    const century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[4..6]), field(s[2..4]), field(s[0..2]))) return .date;
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    const sum = weightedSum(d, &.{ 1, 6, 3, 7, 9, 10, 5, 8, 4, 2 });
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    const check = @mod(@mod(1101 - sum, 11), 10);
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) return null;
    return .checksum;
}
// TESTS
test "checks_modern_prefix_and_legacy_century" {
    try expect("32009999999", null);
    try expect("290200-20017", null);
    try expect("290200-00017", .date);
    try expect("161175-39997", .structure);
    try expect("161175-19998", .checksum);
}

// ==== lietuva-asmens-kodas
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (!(d[0] >= 1 and d[0] <= 6)) return .structure;
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    const century = 1800 + @divTrunc(d[0] - 1, 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))) return .date;
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    var check = @mod(weightedSum(d, &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 1 }), 11);
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10) {
        check = @mod(weightedSum(d, &.{ 3, 4, 5, 6, 7, 8, 9, 1, 2, 3 }), 11);
        // If that is 10 as well, the check digit is 0.
        if (check == 10) check = 0;
    }
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("03309240064", .structure);
    try expect("33319240064", .date);
    try expect("13309240064", .checksum);
}

// ==== hrvatska-osobni-identifikacijski-broj
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    // date or other meaning, so the check is the only rule.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    // 10 (with 0 replaced by 10), then double modulo 11.
    var a: i64 = 10;
    for (d[0..10]) |n| {
        // Add the digit modulo 10.
        a = @mod(a + n, 10);
        // Use 10 instead of 0, so the doubling below never collapses to 0.
        if (a == 0) a = 10;
        // Double modulo 11.
        a = @mod(a * 2, 11);
    }
    // The check digit is 11 minus the final value, with 10 written as 0.
    const check = if (11 - a == 10) 0 else 11 - a;
    // The eleventh digit must match; otherwise Checksum.
    if (check == d[10]) return null;
    return .checksum;
}
// TESTS
test "checks_iso7064_mod_11_10" {
    try expect("69435151530", null);
    try expect("10000000000", null);
    try expect("69435151531", .checksum);
}

// ==== slovenija-emso
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Positions 5-7 are the last three digits of the year of birth.
    const yyy = field(s[4..7]);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    const year = if (yyy < 100) 2000 + yyy else 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(year, field(s[2..4]), field(s[0..2]))) return .date;
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    const n = 11 - @mod(weightedSum(d, &.{ 7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2 }), 11);
    const check = if (n == 11) 0 else n;
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    if (check != 10 and check == d[12]) return null;
    return .checksum;
}
// TESTS
test "checks_millennium_year_and_unissued_ten" {
    try expect("2902000500004", null);
    try expect("0101006500030", null);
    try expect("0101006500090", .checksum);
    try expect("2902900500004", .date);
}

// ==== romania-cod-numeric-personal
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    var buf: [13]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0) return .structure;
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    const county = field(s[7..9]);
    if (!((county >= 1 and county <= 46) or county == 51 or county == 52)) return .structure;
    // Positions 4-5 are the month and 6-7 the day of birth.
    const month = field(s[3..5]);
    const day = field(s[5..7]);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    const century: ?i64 = switch (d[0]) {
        1, 2 => 1900,
        3, 4 => 1800,
        5, 6 => 2000,
        else => null,
    };
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    const date_ok = if (century) |c|
        isCalendarDate(c + field(s[1..3]), month, day)
    else
        isMonthDay(month, day);
    // An impossible date is reported as Date.
    if (!date_ok) return .date;
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    const remainder = @mod(weightedSum(d, &.{ 2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9 }), 11);
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    if ((if (remainder == 10) 1 else remainder) == d[12]) return null;
    return .checksum;
}
// TESTS
test "checks_counties_foreigners_and_remainder_ten" {
    try expect("5000229510010", null);
    try expect("7990229010012", null);
    try expect("1800101010041", null);
    try expect("0800101221144", .structure);
    try expect("1800101471144", .structure);
    try expect("3000229010010", .date);
    try expect("1800101221145", .checksum);
}

// ==== osterreich-sozialversicherungsnummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Serial numbers never start with 0 (Structure).
    if (d[0] == 0) return .structure;
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!isMonthDay(field(s[6..8]), field(s[4..6]))) return .date;
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    const remainder = @mod(weightedSum(d, &.{ 3, 7, 9, 0, 5, 8, 4, 2, 1, 6 }), 11);
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    if (remainder != 10 and remainder == d[3]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0237010180", .structure);
}

// ==== island-kennitala
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    // value is not used (Structure).
    const century: i64 = switch (d[9]) {
        8 => 1800,
        9 => 1900,
        0 => 2000,
        else => return .structure,
    };
    // Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    var day = field(s[0..2]);
    // Remove the organisation offset to get the real day.
    if (day > 40) day -= 40;
    // Positions 5-6 year and 3-4 month; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[4..6]), field(s[2..4]), day)) return .date;
    // Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    // remainder modulo 11, with 11 written as 0.
    const n = 11 - @mod(weightedSum(d, &.{ 3, 2, 7, 6, 5, 4, 3, 2 }), 11);
    const check = if (n == 11) 0 else n;
    // A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
    if (check != 10 and check == d[8]) return null;
    return .checksum;
}
// TESTS
test "checks_organisation_day_century_and_ten" {
    try expect("5201740019", null);
    try expect("2902000080", null);
    try expect("1201740709", .checksum);
    try expect("1201743391", .structure);
    try expect("2902000088", .date);
}

// ==== deutschland-krankenversichertennummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Always ten characters (else Length).
    if (s.len != 10) return .length;
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!isAsciiUpper(s[0]) or !isDigits(s[1..])) return .structure;
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    const position: i64 = s[0] - 'A' + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    var digits: [10]i64 = undefined;
    digits[0] = @divTrunc(position, 10);
    digits[1] = @mod(position, 10);
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    _ = digitsOf(s[1..9], digits[2..]);
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    var sum: i64 = 0;
    for (digits, 0..) |n, i| {
        const product = n * @as(i64, if (i % 2 == 0) 1 else 2);
        sum += @divTrunc(product, 10) + @mod(product, 10);
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    if (@mod(sum, 10) == digitValue(s[9])) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0123456780", .structure);
}

// ==== polska-numer-identyfikacji-podatkowej
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    const remainder = @mod(weightedSum(d, &.{ 6, 5, 7, 2, 3, 4, 5, 6, 7 }), 11);
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    if (remainder != 10 and remainder == d[9]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("0234563218", .checksum);
}

// ==== united-kingdom-national-insurance-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

/// A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
/// never used because they are easily misread.
fn firstOk(c: u8) bool {
    return isAsciiUpper(c) and !byteIn(c, "DFIQUV");
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.len != 9) return .length;
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    const shape = firstOk(s[0]) and
        firstOk(s[1]) and
        s[1] != 'O' and
        isDigits(s[2..8]) and
        (s[8] >= 'A' and s[8] <= 'D');
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape or oneOfStr(s[0..2], &.{ "BG", "GB", "KN", "NK", "NT", "TN", "ZZ" })) return .structure;
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
test "covers_prose_example" {
    try expect("AB123456A", null);
}

// ==== danmark-personnummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Positions 5-6 are the year within the century.
    const yy = field(s[4..6]);
    // Position 7, the first of the four serial digits, encodes the century.
    const d7 = field(s[6..7]);
    // CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    // 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    const century: i64 = switch (d7) {
        0...3 => 1900,
        4, 9 => if (yy <= 36) 2000 else 1900,
        else => if (yy <= 57) 2000 else 1800,
    };
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    // (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    // no checksum is enforced.
    if (isCalendarDate(century + yy, field(s[2..4]), field(s[0..2]))) return null;
    return .date;
}
// TESTS
test "checks_seventh_digit_century_matrix" {
    try expect("290200-4000", null);
    try expect("290200-0000", .date);
    try expect("290258-5000", .date);
    try expect("290240-9000", null);
}

// ==== espana-codigo-de-identificacion-fiscal
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return .characters;
    // Eight digits plus one letter: nine characters (else Length).
    if (s.len != 9) return .length;
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!isDigits(s[0..8]) or !isAsciiUpper(s[8])) return .structure;
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    const table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the
    // conversion to an index always fits).
    const index: usize = @intCast(@mod(number(s[0..8]), 23));
    // Position 9 must be that letter; otherwise Checksum.
    if (table[index] == s[8]) return null;
    return .checksum;
}
// TESTS
test "covers_worked_cases" {
    try expect("99111222J", null);
    try expect("99111222M", .checksum);
}

// ==== nederland-burgerservice-nummer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly nine (else Length).
    if (checkDigits(s, &.{9})) |e| return e;
    // Signed digit values, because the last digit has a negative weight.
    var buf: [9]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    const sum = weightedSum(d, &.{ 9, 8, 7, 6, 5, 4, 3, 2, -1 });
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    if (@mod(sum, 11) == 0 and sum != 0) return null;
    return .checksum;
}
// TESTS
test "checks_elfproef_and_rejects_all_zeros" {
    try expect("111222333", null);
    try expect("000000000", .checksum);
    try expect("111222334", .checksum);
}

// ==== luxembourg-matricule
/// The longest compact form a valid value can have.
const max_compact_length: usize = 13;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (checkDigits(s, &.{13})) |e| return e;
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!isCalendarDate(field(s[0..4]), field(s[4..6]), field(s[6..8]))) return .date;
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    const luhn = luhnValid(s[0..12]);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    var tmp: [12]u8 = undefined;
    @memcpy(tmp[0..11], s[0..11]);
    tmp[11] = s[12];
    const verhoeff = verhoeffValid(&tmp);
    // Both check digits must hold; either failing is Checksum.
    if (luhn and verhoeff) return null;
    return .checksum;
}
// TESTS
test "rejects_each_check_digit" {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    try expect("1893120105742", .checksum);
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    try expect("1893120105733", .checksum);
    // Month 13 does not exist, so the date rule fires before either check digit.
    try expect("1893130105732", .date);
}

test "covers_worked_cases" {
    try expect("189312010573", .length);
}
