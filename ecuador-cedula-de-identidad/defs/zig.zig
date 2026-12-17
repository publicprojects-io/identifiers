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
