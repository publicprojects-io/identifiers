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
