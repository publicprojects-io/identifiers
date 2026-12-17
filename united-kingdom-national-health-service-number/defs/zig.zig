// ==== united-kingdom-national-health-service-number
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
