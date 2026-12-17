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
