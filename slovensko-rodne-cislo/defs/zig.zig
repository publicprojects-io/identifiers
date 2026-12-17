// ==== slovensko-rodne-cislo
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
