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
