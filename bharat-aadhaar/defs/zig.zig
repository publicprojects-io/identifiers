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
