// Private helper snippets for the Zig packages, the Zig twins of ../helpers.rs and ../go/helpers.go.
// The generator copies into each src/root.zig only the snippets its validator uses (and their
// dependencies), so every package is self-contained and shares no code. Format:
// "// ---- name: dep dep ..." then the snippet.
//
// A []const u8 is a sequence of bytes, as Rust's &str is, so s.len and s[i] mean exactly what
// Rust's s.len() and s.as_bytes()[i] mean. The character tests match ASCII bytes only. Numbers
// are i64, as Go's int; number() saturates like Rust's. No helper allocates.

// ---- stripSeparators:
/// Writes the identifier with its separators (space, dot, dash, slash) removed into `out`
/// (at least `value.len` bytes) and returns the written part; nothing else is touched.
fn stripSeparators(value: []const u8, out: []u8) []u8 {
    var n: usize = 0;
    for (value) |c| {
        if (c != ' ' and c != '.' and c != '-' and c != '/') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}

// ---- isAsciiDigit:
/// True when the byte `c` is an ASCII digit.
fn isAsciiDigit(c: u8) bool {
    return c >= '0' and c <= '9';
}

// ---- isAsciiUpper:
/// True when the byte `c` is an ASCII upper-case letter.
fn isAsciiUpper(c: u8) bool {
    return c >= 'A' and c <= 'Z';
}

// ---- isAsciiLower:
/// True when the byte `c` is an ASCII lower-case letter.
fn isAsciiLower(c: u8) bool {
    return c >= 'a' and c <= 'z';
}

// ---- digitValue:
/// The value of a byte as a decimal digit: wrapping unsigned `c -% '0'`, matching Rust's
/// `wrapping_sub(b'0')` so non-digit bytes never go negative.
fn digitValue(c: u8) i64 {
    return @as(i64, c -% '0');
}

// ---- isDigits: isAsciiDigit
/// True when `s` is non-empty and every byte is an ASCII digit.
fn isDigits(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| {
        if (!isAsciiDigit(c)) return false;
    }
    return true;
}

// ---- isUpper: isAsciiUpper
/// True when `s` is non-empty and every byte is an ASCII upper-case letter.
fn isUpper(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| {
        if (!isAsciiUpper(c)) return false;
    }
    return true;
}

// ---- isUpperAlnum: isAsciiDigit isAsciiUpper
/// True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
fn isUpperAlnum(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| {
        if (!isAsciiDigit(c) and !isAsciiUpper(c)) return false;
    }
    return true;
}

// ---- checkDigits: isDigits
/// Every byte a digit (else `.characters`), and one of the allowed lengths (else `.length`).
fn checkDigits(s: []const u8, lengths: []const usize) ?ErrorKind {
    if (!isDigits(s)) return .characters;
    for (lengths) |length| {
        if (s.len == length) return null;
    }
    return .length;
}

// ---- digitsOf: digitValue
/// The value of each byte of an all-digit string, written into `out`; returns the filled part
/// (as many digits as both `s` and `out` have).
fn digitsOf(s: []const u8, out: []i64) []i64 {
    const n = @min(s.len, out.len);
    for (s[0..n], 0..) |c, i| {
        out[i] = digitValue(c);
    }
    return out[0..n];
}

// ---- number: digitValue
/// The decimal value of an all-digit string; a value too large saturates.
fn number(s: []const u8) i64 {
    const max = std.math.maxInt(i64);
    var n: i64 = 0;
    for (s) |c| {
        const d = digitValue(c);
        if (n > @divTrunc(max - d, 10)) {
            n = max;
        } else {
            n = n * 10 + d;
        }
    }
    return n;
}

// ---- field: number
/// The decimal value of a short all-digit field (a day, a month, a year).
fn field(s: []const u8) i64 {
    return number(s);
}

// ---- weightedSum:
/// The sum of each digit times its weight, over as many digits as both lists have.
fn weightedSum(digits: []const i64, weights: []const i64) i64 {
    var sum: i64 = 0;
    const n = @min(digits.len, weights.len);
    for (digits[0..n], weights[0..n]) |d, w| {
        sum += d * w;
    }
    return sum;
}

// ---- modulo: digitValue
/// `digits` (an all-digit string) modulo `n`, digit by digit, so a long number stays exact.
fn modulo(digits: []const u8, n: i64) i64 {
    var r: i64 = 0;
    for (digits) |c| {
        r = @mod(r * 10 + digitValue(c), n);
    }
    return r;
}

// ---- luhnValid: isDigits digitValue
/// True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1).
fn luhnValid(digits: []const u8) bool {
    if (!isDigits(digits)) return false;
    var sum: i64 = 0;
    for (0..digits.len) |i| {
        var d = digitValue(digits[digits.len - 1 - i]);
        if (i % 2 == 1) {
            d *= 2;
            if (d > 9) d -= 9;
        }
        sum += d;
    }
    return @mod(sum, 10) == 0;
}

// ---- verhoeffValid: isDigits
/// True when `digits` (check digit last) passes the Verhoeff check.
fn verhoeffValid(digits: []const u8) bool {
    const d = [10][10]u8{
        .{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 },
        .{ 1, 2, 3, 4, 0, 6, 7, 8, 9, 5 },
        .{ 2, 3, 4, 0, 1, 7, 8, 9, 5, 6 },
        .{ 3, 4, 0, 1, 2, 8, 9, 5, 6, 7 },
        .{ 4, 0, 1, 2, 3, 9, 5, 6, 7, 8 },
        .{ 5, 9, 8, 7, 6, 0, 4, 3, 2, 1 },
        .{ 6, 5, 9, 8, 7, 1, 0, 4, 3, 2 },
        .{ 7, 6, 5, 9, 8, 2, 1, 0, 4, 3 },
        .{ 8, 7, 6, 5, 9, 3, 2, 1, 0, 4 },
        .{ 9, 8, 7, 6, 5, 4, 3, 2, 1, 0 },
    };
    const p = [8][10]u8{
        .{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 },
        .{ 1, 5, 7, 6, 2, 8, 3, 0, 9, 4 },
        .{ 5, 8, 0, 3, 7, 9, 6, 1, 4, 2 },
        .{ 8, 9, 1, 6, 0, 4, 3, 5, 2, 7 },
        .{ 9, 4, 5, 3, 1, 2, 6, 8, 7, 0 },
        .{ 4, 2, 8, 6, 5, 7, 3, 9, 0, 1 },
        .{ 2, 7, 9, 3, 8, 0, 6, 4, 1, 5 },
        .{ 7, 0, 4, 6, 9, 1, 3, 2, 5, 8 },
    };
    if (!isDigits(digits)) return false;
    var c: usize = 0;
    for (0..digits.len) |i| {
        const digit = digits[digits.len - 1 - i] - '0';
        c = d[c][p[i % 8][digit]];
    }
    return c == 0;
}

// ---- isCalendarDate:
/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
fn isCalendarDate(year: i64, month: i64, day: i64) bool {
    const leap = (@mod(year, 4) == 0 and @mod(year, 100) != 0) or @mod(year, 400) == 0;
    const last: i64 = switch (month) {
        1, 3, 5, 7, 8, 10, 12 => 31,
        4, 6, 9, 11 => 30,
        2 => if (leap) 29 else 28,
        else => return false,
    };
    return day >= 1 and day <= last;
}

// ---- isMonthDay: isCalendarDate
/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
fn isMonthDay(month: i64, day: i64) bool {
    return isCalendarDate(2000, month, day);
}

// ---- charCount:
/// The number of Unicode code points in UTF-8 text, as Rust's `s.chars().count()`: every byte
/// that is not a continuation byte (10xxxxxx) starts a character.
fn charCount(s: []const u8) usize {
    var n: usize = 0;
    for (s) |c| {
        if (c & 0xC0 != 0x80) n += 1;
    }
    return n;
}

// ---- isAscii:
/// True when every byte of `s` is ASCII, as Rust's `s.is_ascii()`.
fn isAscii(s: []const u8) bool {
    for (s) |c| {
        if (c >= 0x80) return false;
    }
    return true;
}

// ---- startsWith:
/// True when `s` begins with `prefix`.
fn startsWith(s: []const u8, prefix: []const u8) bool {
    return std.mem.startsWith(u8, s, prefix);
}

// ---- eql:
/// True when `a` and `b` are the same bytes.
fn eql(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}

// ---- oneOf:
/// True when `x` equals one of `values`, as Rust's `[..].contains(&x)`.
fn oneOf(x: i64, values: []const i64) bool {
    for (values) |v| {
        if (v == x) return true;
    }
    return false;
}

// ---- oneOfStr:
/// True when `s` equals one of `values`, as Rust's `[..].contains(&s)` over strings.
fn oneOfStr(s: []const u8, values: []const []const u8) bool {
    for (values) |v| {
        if (std.mem.eql(u8, s, v)) return true;
    }
    return false;
}

// ---- byteIn:
/// True when the byte `c` is one of the bytes of `set`, as Rust's `b"ABC".contains(&c)`.
fn byteIn(c: u8, set: []const u8) bool {
    return std.mem.indexOfScalar(u8, set, c) != null;
}
