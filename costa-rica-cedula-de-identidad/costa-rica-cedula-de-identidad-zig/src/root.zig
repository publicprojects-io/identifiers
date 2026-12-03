//! Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona Física)).
//!
//! A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
//! digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
//! leading zeroes padded. It has no check digit, so only the parts and their lengths can be
//! checked.
//!
//! A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
//! Written with dashes, each part is checked; written as one number, nine digits (or ten with a
//! leading zero) are required. There is no check digit.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - `.length`: too few or too many characters once separators are removed.
//! - `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//!
//! Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
//! that passes is well formed; it does not prove that the identifier was issued.
//!
//! This package is the Zig twin of the Rust crate costa-rica-cedula-de-identidad: same rules, same
//! error kinds, same worked examples. The contract is in spec/index.md. It needs only the Zig
//! standard library.
//!
//! ```zig
//! const id = @import("costa_rica_cedula_de_identidad");
//! _ = id.validate("1-0613-0584"); // null
//! const parsed = try id.Identifier.parse("1-0613-0584");
//! _ = parsed.value(); // "106130584"
//! ```

const std = @import("std");

/// Why an identifier failed validation: which rule it broke.
///
/// The kinds are the same in every identifier package of this family, and match the Rust
/// crates' Error variants. Neither a kind nor its description contains any part of the input,
/// so both are safe to log.
pub const ErrorKind = enum {
    /// Characters: Characters that cannot appear in this identifier. For this identifier: a
    /// character outside the identifier's alphabet, such as a letter where only digits belong, a
    /// lower-case letter, or a symbol.
    characters,

    /// Length: The wrong number of characters. For this identifier: too few or too many characters
    /// once separators are removed.
    length,

    /// Checksum: The check digit or check letter does not match. Never reported by this identifier;
    /// it exists so that every identifier package has the same error kinds.
    checksum,

    /// Date: An embedded date of birth that is not a real calendar date. Never reported by this
    /// identifier; it exists so that every identifier package has the same error kinds.
    date,

    /// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
    /// impossible serial). For this identifier: a rule of the scheme is broken, such as an
    /// unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    /// never issued.
    structure,

    /// A short lower-case description of the rule, the same text as the Rust crate's Display.
    /// It never contains any part of the input.
    pub fn description(self: ErrorKind) []const u8 {
        return switch (self) {
            .characters => "characters that cannot appear in this identifier",
            .length => "the wrong number of characters",
            .checksum => "the check digit or check letter does not match",
            .date => "an embedded date that is not a real calendar date",
            .structure => "a structural rule of the scheme is broken",
        };
    }

    /// The member of `ParseError` for this kind.
    pub fn toError(self: ErrorKind) ParseError {
        return switch (self) {
            .characters => error.Characters,
            .length => error.Length,
            .checksum => error.Checksum,
            .date => error.Date,
            .structure => error.Structure,
        };
    }

    /// The kind for a member of `ParseError`.
    pub fn fromError(err: ParseError) ErrorKind {
        return switch (err) {
            error.Characters => .characters,
            error.Length => .length,
            error.Checksum => .checksum,
            error.Date => .date,
            error.Structure => .structure,
        };
    }
};

/// The errors `Identifier.parse` returns: one per `ErrorKind`, converted with
/// `ErrorKind.toError` and `ErrorKind.fromError`.
pub const ParseError = error{ Characters, Length, Checksum, Date, Structure };

// ---------------------------------------------------------------------------------------------
// Implementation details: the validator and the helpers it uses. Not part of the API.
//
// The validator receives the compact form and applies the scheme's rules in order, returning the
// first rule broken, or null when every rule passes. It returns exactly what the Rust crate's
// validator returns for the same input. Each identifier package carries its own copy of the
// helpers it uses, so the packages share no code and have no dependencies.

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

/// True when the byte `c` is an ASCII digit.
fn isAsciiDigit(c: u8) bool {
    return c >= '0' and c <= '9';
}

/// True when `s` is non-empty and every byte is an ASCII digit.
fn isDigits(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| {
        if (!isAsciiDigit(c)) return false;
    }
    return true;
}

/// Every byte a digit (else `.characters`), and one of the allowed lengths (else `.length`).
fn checkDigits(s: []const u8, lengths: []const usize) ?ErrorKind {
    if (!isDigits(s)) return .characters;
    for (lengths) |length| {
        if (s.len == length) return null;
    }
    return .length;
}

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

/// Inputs up to this many bytes are compacted in a stack buffer; longer ones in a temporary
/// buffer from `std.heap.page_allocator`.
const stack_buffer_len: usize = 256;

/// Calls `f(context, compact form of value)` and returns its result, with the compact form in a
/// stack buffer, or for long input in a temporary heap buffer.
fn withCompact(value: []const u8, comptime R: type, context: anytype, comptime f: fn (@TypeOf(context), []const u8) R) R {
    var stack: [stack_buffer_len + compact_growth]u8 = undefined;
    const need = compactBufferLen(value.len);
    if (need <= stack.len) {
        return f(context, compactUnchecked(value, stack[0..need]));
    }
    const heap = std.heap.page_allocator.alloc(u8, need) catch @panic("out of memory");
    defer std.heap.page_allocator.free(heap);
    return f(context, compactUnchecked(value, heap));
}

/// Validates the compact form and, when it is valid and `into` is not null, stores it there.
fn validateInto(into: ?*Identifier, s: []const u8) ?ErrorKind {
    if (validateCompact(s)) |kind| return kind;
    if (into) |dest| {
        // A valid compact form is never longer than max_compact_length (validateCompact checks
        // the length), so it always fits.
        if (s.len > Identifier.capacity) @panic("valid value longer than its capacity");
        @memcpy(dest.bytes[0..s.len], s);
        dest.len = @intCast(s.len);
    }
    return null;
}

// ---------------------------------------------------------------------------------------------
// Public API.

/// Validates a Identity Card Number (Costa Rica).
///
/// The value is first reduced to its `compact` form; the rules then run in order and the first
/// one broken is returned. The errors this identifier can report, in that order:
///
/// - `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - `.length`: too few or too many characters once separators are removed.
/// - `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
///
/// Returns null when every rule passes, otherwise the first rule broken. A passing value is well
/// formed; it is not proof that the identifier was issued. The value is read as bytes.
pub fn validate(value: []const u8) ?ErrorKind {
    // Separators are removed first, then the identifier's own rules run on what remains.
    return withCompact(value, ?ErrorKind, @as(?*Identifier, null), validateInto);
}

/// True when `validate` accepts the identifier.
pub fn isValid(value: []const u8) bool {
    return validate(value) == null;
}

/// The number of bytes `compact` may write for a value of `len` bytes: the size its `out`
/// buffer needs. Usable at comptime to size an array.
pub fn compactBufferLen(len: usize) usize {
    return len + compact_growth;
}

/// The identifier as the validator reads it: separators removed (keeps nothing but digits; the
/// written form P-TTTT-AAAA is checked part by part); nothing else is touched.
///
/// Writes the compact form into `out`, which must hold at least `compactBufferLen(value.len)`
/// bytes (it panics otherwise), and returns the written part of `out`. `validate` calls this
/// first, and `Identifier` stores its result. It never fails: validation, not normalization,
/// decides whether a value is acceptable. Applying it twice gives the same result as applying it
/// once.
pub fn compact(value: []const u8, out: []u8) []u8 {
    if (out.len < compactBufferLen(value.len)) @panic("compact: the output buffer is too small");
    return compactUnchecked(value, out);
}

/// The compact form of `value` (see `compact`) in memory from `allocator`, which the caller
/// frees.
pub fn compactAlloc(allocator: std.mem.Allocator, value: []const u8) std.mem.Allocator.Error![]u8 {
    const buffer = try allocator.alloc(u8, compactBufferLen(value.len));
    errdefer allocator.free(buffer);
    const n = compactUnchecked(value, buffer).len;
    return allocator.realloc(buffer, n);
}

/// A Identity Card Number (Costa Rica) that has passed `validate`, held in its `compact` form in a
/// fixed inline buffer: copying it copies the value, and it needs no allocator and no deinit.
///
/// Make one only with `parse`, which validates first, so holding one proves the value is well
/// formed. Do not set the fields directly.
pub const Identifier = struct {
    /// The longest compact form a valid value can have, in bytes.
    pub const capacity: usize = max_compact_length;

    /// The compact form is `bytes[0..len]`.
    bytes: [capacity]u8,
    len: u8,

    /// Validates the identifier and keeps its `compact` form; the error names the first rule
    /// broken.
    pub fn parse(input: []const u8) ParseError!Identifier {
        var result: Identifier = .{ .bytes = undefined, .len = 0 };
        if (withCompact(input, ?ErrorKind, @as(?*Identifier, &result), validateInto)) |kind| {
            return kind.toError();
        }
        return result;
    }

    /// The identifier in its compact form; the slice points into `self`.
    pub fn value(self: *const Identifier) []const u8 {
        return self.bytes[0..self.len];
    }

    /// True when both hold the same compact form.
    pub fn eql(self: *const Identifier, other: *const Identifier) bool {
        return std.mem.eql(u8, self.value(), other.value());
    }

    /// Writes the compact form, for `{f}` in a format string.
    pub fn format(self: *const Identifier, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        try writer.writeAll(self.value());
    }
};

// ---------------------------------------------------------------------------------------------
// Tests: the worked examples of spec/index.md, the properties every identifier package of this
// family shares, and the scheme-specific cases ported from the Rust crate. The README examples
// are in readme_test.zig.

/// Asserts the result of `validate` for one value; null means valid.
fn expect(value: []const u8, want: ?ErrorKind) !void {
    std.testing.expectEqual(want, validate(value)) catch |err| {
        std.debug.print("validate(\"{s}\")\n", .{value});
        return err;
    };
}

/// Asserts the compact form of one value.
fn expectCompact(value: []const u8, want: []const u8) !void {
    const got = try compactAlloc(std.testing.allocator, value);
    defer std.testing.allocator.free(got);
    try std.testing.expectEqualStrings(want, got);
}

const WorkedExample = struct { value: []const u8, want: ?ErrorKind };

/// Every worked example in spec/index.md, with its documented result (null when valid).
const worked = [_]WorkedExample{
    .{ .value = "1-0613-0584", .want = null },
    .{ .value = "1-613-584", .want = null },
    .{ .value = "0106130584", .want = null },
    .{ .value = "0006130584", .want = .structure },
    .{ .value = "10613058", .want = .length },
    .{ .value = "§-0613-0584", .want = .characters },
};

/// Appends `part` to `buffer` at `n.*`.
fn append(buffer: []u8, n: *usize, part: []const u8) void {
    @memcpy(buffer[n.* .. n.* + part.len], part);
    n.* += part.len;
}

/// The byte length of the UTF-8 character that starts at `s[i]`.
fn charLen(s: []const u8, i: usize) usize {
    var j = i + 1;
    while (j < s.len and s[j] & 0xC0 == 0x80) j += 1;
    return j - i;
}

test "example is valid and every constructor agrees" {
    try expect("1-0613-0584", null);
    try std.testing.expect(isValid("1-0613-0584"));
    const parsed = try Identifier.parse("1-0613-0584");
    try expectCompact("1-0613-0584", parsed.value());
    try std.testing.expectEqualStrings("106130584", parsed.value());
    const again = try Identifier.parse(parsed.value());
    try std.testing.expect(parsed.eql(&again));
    var printed: [Identifier.capacity]u8 = undefined;
    try std.testing.expectEqualStrings("106130584", try std.fmt.bufPrint(&printed, "{f}", .{parsed}));
    try std.testing.expect(9 <= Identifier.capacity);
}

test "worked examples" {
    for (worked) |w| {
        try expect(w.value, w.want);
        try std.testing.expectEqual(w.want == null, isValid(w.value));
        if (Identifier.parse(w.value)) |parsed| {
            try std.testing.expect(w.want == null);
            try expectCompact(w.value, parsed.value());
        } else |err| {
            try std.testing.expectEqual(w.want, ErrorKind.fromError(err));
        }
    }
}

test "compact is idempotent" {
    for (worked) |w| {
        const once = try compactAlloc(std.testing.allocator, w.value);
        defer std.testing.allocator.free(once);
        try expectCompact(once, once);
        try expect(once, w.want);
    }
}

test "validation is total" {
    const example = "1-0613-0584";
    const replacements = [_][]const u8{ "\xc3\xa9", "\xe2\x82\xac", "\xf0\x9d\x9f\x98", "\x00", "a", "Z", "-", " " };
    const wide = [_][]const u8{ "\xc3\xa9", "\xc3\x9f", "\xc3\x91", "\xf0\x9d\x9f\x98" };
    var buffer: [512]u8 = undefined;
    var out: [512]u8 = undefined;
    var i: usize = 0;
    while (i < example.len) : (i += charLen(example, i)) {
        const next = i + charLen(example, i);
        for (replacements) |r| {
            var n: usize = 0;
            append(&buffer, &n, example[0..i]);
            append(&buffer, &n, r);
            append(&buffer, &n, example[next..]);
            _ = validate(buffer[0..n]);
            _ = compact(buffer[0..n], &out);
            _ = Identifier.parse(buffer[0..n]) catch {};
        }
        // A two-byte or four-byte character in place of two characters.
        if (next < example.len) {
            const after = next + charLen(example, next);
            for (wide) |r| {
                var n: usize = 0;
                append(&buffer, &n, example[0..i]);
                append(&buffer, &n, r);
                append(&buffer, &n, example[after..]);
                _ = validate(buffer[0..n]);
            }
        }
    }
    const units = [_][]const u8{ "0", "9", "A", "\xc3\xa9", "\xe2\x82\xac", "\xc2\xa7" };
    for (0..40) |count| {
        for (units) |unit| {
            var n: usize = 0;
            for (0..count) |_| append(&buffer, &n, unit);
            _ = validate(buffer[0..n]);
            _ = compact(buffer[0..n], &out);
            _ = Identifier.parse(buffer[0..n]) catch {};
        }
    }
    // Long input, overlong/control bytes, and bytes that are not UTF-8 at all, are strings too.
    const long: [100000]u8 = @splat('9');
    _ = validate(&long);
    _ = validate("\xff\xfe");
    _ = compact("\xff\xfe", &out);
    for ([_][]const u8{ "\xc0\xa0", "\xe0\x80\xa0", "\xf0\x80\x80\xa0", "\xed\xa0\x80", "\xf4\x90\x80\x80", "\x00\x01\x1f\x2f\x80\xff" }) |edge| {
        _ = validate(edge);
        _ = compact(edge, &out);
        _ = Identifier.parse(edge) catch {};
    }
    _ = validate("");
}

test "errors name the rule and never echo the input" {
    try std.testing.expectEqual(ErrorKind.characters, validate("§-0613-0584").?);
    try std.testing.expectError(error.Characters, Identifier.parse("§-0613-0584"));
    try std.testing.expectEqualStrings("the check digit or check letter does not match", ErrorKind.checksum.description());
    const kinds = [_]ErrorKind{ .characters, .length, .checksum, .date, .structure };
    for (kinds, 0..) |kind, i| {
        try std.testing.expectEqual(i, @backingInt(kind));
        try std.testing.expect(kind.description().len > 0);
        try std.testing.expect(std.mem.indexOf(u8, kind.description(), "\xc2\xa7") == null);
        try std.testing.expectEqual(kind, ErrorKind.fromError(kind.toError()));
    }
    try std.testing.expectEqual(0, @backingInt(ErrorKind.characters));
    try std.testing.expectEqual(4, @backingInt(ErrorKind.structure));
}

test "compact of empty input" {
    var out: [compactBufferLen(0)]u8 = undefined;
    try std.testing.expectEqualStrings("", compact("", &out));
    const empty = try compactAlloc(std.testing.allocator, "");
    defer std.testing.allocator.free(empty);
    try std.testing.expectEqual(0, empty.len);
}

test "compactAlloc frees buffer when realloc fails" {
    var failing = std.testing.FailingAllocator.init(std.testing.allocator, .{ .fail_index = 0 });
    try std.testing.expectError(error.OutOfMemory, compactAlloc(failing.allocator(), "1-0613-0584"));

    const ShrinkFailAllocator = struct {
        backing: std.mem.Allocator,
        allocated: bool = false,
        fn alloc(ctx: *anyopaque, len: usize, alignment: std.mem.Alignment, ret_addr: usize) ?[*]u8 {
            const self: *@This() = @ptrCast(@alignCast(ctx));
            if (self.allocated) return null;
            self.allocated = true;
            return self.backing.rawAlloc(len, alignment, ret_addr);
        }
        fn resize(_: *anyopaque, _: []u8, _: std.mem.Alignment, _: usize, _: usize) bool {
            return false;
        }
        fn remap(_: *anyopaque, _: []u8, _: std.mem.Alignment, _: usize, _: usize) ?[*]u8 {
            return null;
        }
        fn free(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, ret_addr: usize) void {
            const self: *@This() = @ptrCast(@alignCast(ctx));
            self.backing.rawFree(memory, alignment, ret_addr);
        }
        fn allocator(self: *@This()) std.mem.Allocator {
            return .{
                .ptr = self,
                .vtable = &.{ .alloc = alloc, .resize = resize, .remap = remap, .free = free },
            };
        }
    };
    var shrink_fail = ShrinkFailAllocator{ .backing = std.testing.allocator };
    try std.testing.expectError(error.OutOfMemory, compactAlloc(shrink_fail.allocator(), "1-0613-0584"));
}

// Scheme-specific cases, ported from the Rust crate's tests.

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
