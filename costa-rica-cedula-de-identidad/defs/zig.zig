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
