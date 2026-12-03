#!/usr/bin/env python3
"""Generate one self-contained Zig package per national identifier.

Each package is the Zig twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/zig/defs/*.zig (see FORMAT.md). Packages share no code.

Usage: python3 -I generator/zig/generate_zig.py [slug-or-def-name ...]
Output: <crate>/<crate>-zig/
"""

import re
import sys
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

ZIG_VERSION = "0.17.1"
ALIAS = "id"  # the name the README examples import the package as
STACK_BUFFER = 256  # inputs up to this many bytes are compacted on the stack


def s(v):
    """A Zig string literal: printable ASCII and UTF-8 text kept, control bytes as \\xNN."""
    out = []
    for ch in v:
        o = ord(ch)
        if ch in '"\\':
            out.append("\\" + ch)
        elif o < 32 or o == 127:
            out.append(f"\\x{o:02x}")
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def indent(text, n=4):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def doc(text, prefix="/// "):
    return lc.wrap(text, prefix)


def kind_tag(k):
    return f".{k.lower()}"


def zon_name(lib):
    """The package name for build.zig.zon, which allows at most 32 bytes: the library name, cut
    at 32 bytes (and at a word boundary when that keeps it at least 24 bytes long)."""
    if len(lib) <= 32:
        return lib
    cut = lib[:32]
    if lib[32] != "_" and "_" in cut[24:]:
        cut = cut[:cut.rindex("_")]
    return cut.rstrip("_")


def fingerprint(name):
    """A package fingerprint as `zig init` makes it: the CRC-32 of the name in the high 32 bits
    and an id in the low 32 bits (here derived from the name, so regeneration is stable)."""
    ident = zlib.crc32(("publicprojects-io/" + name).encode()) or 1
    if ident == 0xFFFFFFFF:
        ident = 0xFFFFFFFE
    return f"0x{(zlib.crc32(name.encode()) << 32) | ident:016x}"


def tutorial(c):
    """(title, body) pairs: each body is top-level Zig for a file that has
    `const std = @import("std");` and `const id = @import("<lib>");`, and is run as tests."""
    a = ALIAS
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    msgs = "\n".join(f"        {kind_tag(k)} => {s(rs.USER_MESSAGES[k])}," for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", f"""test "validate what the user typed" {{
    const typed = {ex};
    if ({a}.validate(typed)) |kind| {{
        // A rule is broken: `kind` names it, and `kind.description()` describes it.
        std.debug.print("rejected: {{s}}\\n", .{{kind.description()}});
        return error.TestUnexpectedResult;
    }}
    // No rule is broken: accept the value.
    try std.testing.expect({a}.isValid(typed));
}}"""),
        ("2. Tell the user what is wrong", f"""fn message(kind: {a}.ErrorKind) []const u8 {{
    return switch (kind) {{
{msgs}
    }};
}}

test "tell the user what is wrong" {{
    const kind = {a}.validate({bad}) orelse return error.TestUnexpectedResult;
    try std.testing.expectEqualStrings({s(rs.USER_MESSAGES["Characters"])}, message(kind));
}}"""),
        ("3. Keep the validated value", f"""test "keep the validated value" {{
    const parsed = try {a}.Identifier.parse({ex});
    try std.testing.expectEqualStrings({cex}, parsed.value());
    try std.testing.expectEqual({len(c.compact_example.encode("utf-8"))}, parsed.value().len);
}}"""),
        ("4. Normalize before storing", f"""test "normalize before storing" {{
    const typed = {ex};
    var buffer: [{a}.compactBufferLen(typed.len)]u8 = undefined;
    try std.testing.expectEqualStrings({cex}, {a}.compact(typed, &buffer));

    // Or let an allocator size the buffer.
    const owned = try {a}.compactAlloc(std.testing.allocator, typed);
    defer std.testing.allocator.free(owned);
    try std.testing.expectEqualStrings({cex}, owned);
}}"""),
        ("5. Check many values at once", f"""test "check many values at once" {{
    const inputs = [_][]const u8{{ {ex}, {bad}, "" }};
    var accepted: usize = 0;
    var problems: usize = 0;
    for (inputs) |input| {{
        if ({a}.isValid(input)) {{
            accepted += 1;
        }} else {{
            problems += 1;
        }}
    }}
    try std.testing.expectEqual(1, accepted);
    try std.testing.expectEqual(2, problems);
}}"""),
        ("6. Catch an invalid value", f"""test "catch an invalid value" {{
    if ({a}.Identifier.parse({bad})) |_| {{
        return error.TestUnexpectedResult;
    }} else |err| {{
        try std.testing.expectEqual(error.Characters, err);
        const kind = {a}.ErrorKind.fromError(err);
        try std.testing.expectEqual({a}.ErrorKind.characters, kind);
        try std.testing.expectEqualStrings({s(lc.MESSAGES["Characters"])}, kind.description());
    }}
}}"""),
    ]


def readme_snippet(c, body):
    return f"""const std = @import("std");
const {ALIAS} = @import("{c.lib}");

{body}"""


def lang(c):
    a = ALIAS
    repo = lc.REPOSITORY.format(name=c.pkg)
    public_rows = []
    if "luhnCheckPasses" in c.zig_public:
        public_rows.append(["`luhnCheckPasses(value: []const u8) bool`", "Advisory Luhn check; a failure does not make the value invalid."])
    return {
        "lang": "Zig",
        "fence": "zig",
        "title": c.pkg,
        "install": f"""Add the package to your `build.zig.zon` under the name `{c.lib}`:

```sh
zig fetch --save={c.lib} git+{repo}#v{rs.VERSION}
```

Then import its module in `build.zig`:

```zig
const dep = b.dependency("{c.lib}", .{{ .target = target, .optimize = optimize }});
exe.root_module.addImport("{c.lib}", dep.module("{c.lib}"));
```""",
        "requirement": f"The package needs Zig {ZIG_VERSION} or later and only the standard library. Import it as `const {a} = @import(\"{c.lib}\");`.",
        "quick": f"""const {a} = @import("{c.lib}");

// A well-formed value passes.
_ = {a}.validate({s(c.example)}); // null
_ = {a}.isValid({s(c.example)}); // true

// A malformed value fails with the rule it broke.
_ = {a}.validate({s(c.bad)}); // .characters""",
        "tutorial": [(t, readme_snippet(c, b)) for t, b in tutorial(c)],
        "result": lambda r: "null" if r == "Ok" else kind_tag(r),
        "kind": kind_tag,
        "api_rows": [
            ["`validate(value: []const u8) ?ErrorKind`", "Check a value; on failure, name the rule it broke (`null` means valid)."],
            ["`isValid(value: []const u8) bool`", "Check a value when only yes or no matters."],
            ["`compact(value: []const u8, out: []u8) []u8`", "The normalized form that is validated and stored, written into a caller buffer of at least `compactBufferLen(value.len)` bytes."],
            ["`compactBufferLen(len: usize) usize`", "The buffer size `compact` needs for a value of `len` bytes (usable at comptime)."],
            ["`compactAlloc(allocator, value) ![]u8`", "The compact form in memory from `allocator`; the caller frees it."],
            ["`Identifier`", "A validated value in a fixed inline buffer: `parse` (returns `ParseError!Identifier`), `value`, `eql`, and `format` for `{f}`."],
            ["`ErrorKind`", "`.characters`, `.length`, `.checksum`, `.date`, `.structure`; `description()` gives a fixed description, `toError()` and `fromError()` convert to and from `ParseError`."],
            ["`ParseError`", "`error{Characters, Length, Checksum, Date, Structure}`, returned by `Identifier.parse`."],
        ] + public_rows,
        "null_note": "Every function is total over byte strings and never allocates, except `compactAlloc`, and `validate`, `isValid`, `Identifier.parse` for input longer than 256 bytes, which take a temporary buffer from `std.heap.page_allocator` (and panic only if memory is exhausted, as the Rust crate aborts). The input is read as bytes, as Rust reads a `&str`; UTF-8 is expected but never required. Full documentation is in the doc comments of `src/root.zig`.",
        "design": [
            "**One file.** The library is `src/root.zig`, with no dependencies beyond the Zig standard library and no global state.",
            "**Checked.** `zig fmt --check`, and the tests in Debug and ReleaseSafe, where any integer overflow or out-of-bounds access is caught; byte-level ASCII tests, as the Rust crate's.",
        ],
        "development": "zig build test                          # unit tests, worked examples and the README examples\nzig build test -Doptimize=ReleaseSafe\nzig fmt --check .",
        "doc_word": "doc comments",
        "package_id": c.lib,
        "source": "src/root.zig",
        "advisory_fn": "luhnCheckPasses",
        "names": {
            "compact_sig": "fn compact(value: []const u8, out: []u8) []u8",
            "null_clause": "; never fails, given a buffer of `compactBufferLen(value.len)` bytes",
            "idempotent": "compact(compact(x)) == compact(x)",
            "validate_sig": "fn validate(value: []const u8) ?ErrorKind",
            "valid_means": "`null`",
            "rust_map": "`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `.k`",
        },
        "contract": [
            "`validate` returns either `null` or one `ErrorKind`.",
            "`isValid(x)` is true exactly when `validate(x)` is `null`.",
            "`Identifier.parse(x)` returns the error of `validate(x).?.toError()` exactly when `validate(x)` is not `null`; otherwise an `Identifier` holding `compact(x)`.",
            "`Identifier.value()` is the compact form; two values are `eql` when their compact forms are equal.",
            "`ErrorKind.description()` gives the fixed description of the kind, never any part of the input.",
        ],
    }


def split_public(code):
    """The section's code before `// PUBLIC` (private) and after it (public)."""
    private, _, public = code.partition("// PUBLIC\n")
    return private.rstrip() + "\n", public.strip()


def source(c, zdef, helpers, order):
    i = c.info
    private, public = split_public(zdef["code"])
    if not re.search(r"\bfn compactUnchecked\(", private):
        private += "\n/// Separators removed; see `compact`.\nfn compactUnchecked(value: []const u8, out: []u8) []u8 {\n    return stripSeparators(value, out);\n}\n"
    if not re.search(r"\bconst compact_growth\b", private):
        private += "\n/// How many bytes the compact form can be longer than the input: none.\nconst compact_growth: usize = 0;\n"
    helper_code = "\n".join(lc.used_helper_code(private + "\n" + public, helpers, order))
    errs = "\n".join(f"//! - `{kind_tag(k)}`: {rs.ERROR_GUIDE[k]}." for k in c.errors)
    errs_doc = "\n".join(f"/// - `{kind_tag(k)}`: {rs.ERROR_GUIDE[k]}." for k in c.errors)
    kinds = "\n\n".join(f"{doc(f'{k}: ' + lc.kind_doc(k, c.errors), '    /// ')}\n    {k.lower()}," for k in lc.KINDS)
    describe = "\n".join(f"            {kind_tag(k)} => {s(t)}," for k, _, t in rs.ERRORS)
    to_err = "\n".join(f"            {kind_tag(k)} => error.{k}," for k in lc.KINDS)
    from_err = "\n".join(f"            error.{k} => {kind_tag(k)}," for k in lc.KINDS)
    ex, cex = s(c.example), s(c.compact_example)
    public_block = ""
    if public:
        public_block = f"""
// ---------------------------------------------------------------------------------------------
// Further public functions of this identifier.

{public}
"""
    return f'''//! Validate the {i['name_en']} of {i['country_en']} ({i['name']}).
//!
{doc(i['description'], '//! ')}
//!
{doc(rs.md_doc(c.meta['doc'], 'luhnCheckPasses'), '//! ')}
//!
//! The rules are tried in order and the first one broken is reported:
//!
{errs}
//!
//! Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
//! that passes is well formed; it does not prove that the identifier was issued.
//!
{doc(f"This package is the Zig twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md. It needs only the Zig standard library.", '//! ')}
//!
//! ```zig
//! const {ALIAS} = @import("{c.lib}");
//! _ = {ALIAS}.validate({ex}); // null
//! const parsed = try {ALIAS}.Identifier.parse({ex});
//! _ = parsed.value(); // {cex}
//! ```

const std = @import("std");

/// Why an identifier failed validation: which rule it broke.
///
/// The kinds are the same in every identifier package of this family, and match the Rust
/// crates' Error variants. Neither a kind nor its description contains any part of the input,
/// so both are safe to log.
pub const ErrorKind = enum {{
{kinds}

    /// A short lower-case description of the rule, the same text as the Rust crate's Display.
    /// It never contains any part of the input.
    pub fn description(self: ErrorKind) []const u8 {{
        return switch (self) {{
{describe}
        }};
    }}

    /// The member of `ParseError` for this kind.
    pub fn toError(self: ErrorKind) ParseError {{
        return switch (self) {{
{to_err}
        }};
    }}

    /// The kind for a member of `ParseError`.
    pub fn fromError(err: ParseError) ErrorKind {{
        return switch (err) {{
{from_err}
        }};
    }}
}};

/// The errors `Identifier.parse` returns: one per `ErrorKind`, converted with
/// `ErrorKind.toError` and `ErrorKind.fromError`.
pub const ParseError = error{{ Characters, Length, Checksum, Date, Structure }};

// ---------------------------------------------------------------------------------------------
// Implementation details: the validator and the helpers it uses. Not part of the API.
//
// The validator receives the compact form and applies the scheme's rules in order, returning the
// first rule broken, or null when every rule passes. It returns exactly what the Rust crate's
// validator returns for the same input. Each identifier package carries its own copy of the
// helpers it uses, so the packages share no code and have no dependencies.

{helper_code.rstrip()}

{private.rstrip()}

/// Inputs up to this many bytes are compacted in a stack buffer; longer ones in a temporary
/// buffer from `std.heap.page_allocator`.
const stack_buffer_len: usize = {STACK_BUFFER};

/// Calls `f(context, compact form of value)` and returns its result, with the compact form in a
/// stack buffer, or for long input in a temporary heap buffer.
fn withCompact(value: []const u8, comptime R: type, context: anytype, comptime f: fn (@TypeOf(context), []const u8) R) R {{
    var stack: [stack_buffer_len + compact_growth]u8 = undefined;
    const need = compactBufferLen(value.len);
    if (need <= stack.len) {{
        return f(context, compactUnchecked(value, stack[0..need]));
    }}
    const heap = std.heap.page_allocator.alloc(u8, need) catch @panic("out of memory");
    defer std.heap.page_allocator.free(heap);
    return f(context, compactUnchecked(value, heap));
}}

/// Validates the compact form and, when it is valid and `into` is not null, stores it there.
fn validateInto(into: ?*Identifier, s: []const u8) ?ErrorKind {{
    if (validateCompact(s)) |kind| return kind;
    if (into) |dest| {{
        // A valid compact form is never longer than max_compact_length (validateCompact checks
        // the length), so it always fits.
        if (s.len > Identifier.capacity) @panic("valid value longer than its capacity");
        @memcpy(dest.bytes[0..s.len], s);
        dest.len = @intCast(s.len);
    }}
    return null;
}}

// ---------------------------------------------------------------------------------------------
// Public API.

{doc(f"Validates a {i['name_en']} ({i['country_en']}).")}
///
/// The value is first reduced to its `compact` form; the rules then run in order and the first
/// one broken is returned. The errors this identifier can report, in that order:
///
{errs_doc}
///
/// Returns null when every rule passes, otherwise the first rule broken. A passing value is well
/// formed; it is not proof that the identifier was issued. The value is read as bytes.
pub fn validate(value: []const u8) ?ErrorKind {{
    // Separators are removed first, then the identifier's own rules run on what remains.
    return withCompact(value, ?ErrorKind, @as(?*Identifier, null), validateInto);
}}

/// True when `validate` accepts the identifier.
pub fn isValid(value: []const u8) bool {{
    return validate(value) == null;
}}

/// The number of bytes `compact` may write for a value of `len` bytes: the size its `out`
/// buffer needs. Usable at comptime to size an array.
pub fn compactBufferLen(len: usize) usize {{
    return len + compact_growth;
}}

{doc(c.compact_rule)}
///
/// Writes the compact form into `out`, which must hold at least `compactBufferLen(value.len)`
/// bytes (it panics otherwise), and returns the written part of `out`. `validate` calls this
/// first, and `Identifier` stores its result. It never fails: validation, not normalization,
/// decides whether a value is acceptable. Applying it twice gives the same result as applying it
/// once.
pub fn compact(value: []const u8, out: []u8) []u8 {{
    if (out.len < compactBufferLen(value.len)) @panic("compact: the output buffer is too small");
    return compactUnchecked(value, out);
}}

/// The compact form of `value` (see `compact`) in memory from `allocator`, which the caller
/// frees.
pub fn compactAlloc(allocator: std.mem.Allocator, value: []const u8) std.mem.Allocator.Error![]u8 {{
    const buffer = try allocator.alloc(u8, compactBufferLen(value.len));
    errdefer allocator.free(buffer);
    const n = compactUnchecked(value, buffer).len;
    return allocator.realloc(buffer, n);
}}

{doc(f"A {i['name_en']} ({i['country_en']}) that has passed `validate`, held in its `compact` form in a fixed inline buffer: copying it copies the value, and it needs no allocator and no deinit.")}
///
/// Make one only with `parse`, which validates first, so holding one proves the value is well
/// formed. Do not set the fields directly.
pub const Identifier = struct {{
    /// The longest compact form a valid value can have, in bytes.
    pub const capacity: usize = max_compact_length;

    /// The compact form is `bytes[0..len]`.
    bytes: [capacity]u8,
    len: u8,

    /// Validates the identifier and keeps its `compact` form; the error names the first rule
    /// broken.
    pub fn parse(input: []const u8) ParseError!Identifier {{
        var result: Identifier = .{{ .bytes = undefined, .len = 0 }};
        if (withCompact(input, ?ErrorKind, @as(?*Identifier, &result), validateInto)) |kind| {{
            return kind.toError();
        }}
        return result;
    }}

    /// The identifier in its compact form; the slice points into `self`.
    pub fn value(self: *const Identifier) []const u8 {{
        return self.bytes[0..self.len];
    }}

    /// True when both hold the same compact form.
    pub fn eql(self: *const Identifier, other: *const Identifier) bool {{
        return std.mem.eql(u8, self.value(), other.value());
    }}

    /// Writes the compact form, for `{{f}}` in a format string.
    pub fn format(self: *const Identifier, writer: *std.Io.Writer) std.Io.Writer.Error!void {{
        try writer.writeAll(self.value());
    }}
}};
{public_block}
{tests(c, zdef)}'''


def tests(c, zdef):
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    worked = "\n".join(f"    .{{ .value = {s(v)}, .want = {'null' if r == 'Ok' else kind_tag(r)} }}," for v, r in c.examples)
    extra = zdef["tests"]
    extra_block = f"\n// Scheme-specific cases, ported from the Rust crate's tests.\n\n{extra}\n" if extra else ""
    return f'''// ---------------------------------------------------------------------------------------------
// Tests: the worked examples of spec/index.md, the properties every identifier package of this
// family shares, and the scheme-specific cases ported from the Rust crate. The README examples
// are in readme_test.zig.

/// Asserts the result of `validate` for one value; null means valid.
fn expect(value: []const u8, want: ?ErrorKind) !void {{
    std.testing.expectEqual(want, validate(value)) catch |err| {{
        std.debug.print("validate(\\"{{s}}\\")\\n", .{{value}});
        return err;
    }};
}}

/// Asserts the compact form of one value.
fn expectCompact(value: []const u8, want: []const u8) !void {{
    const got = try compactAlloc(std.testing.allocator, value);
    defer std.testing.allocator.free(got);
    try std.testing.expectEqualStrings(want, got);
}}

const WorkedExample = struct {{ value: []const u8, want: ?ErrorKind }};

/// Every worked example in spec/index.md, with its documented result (null when valid).
const worked = [_]WorkedExample{{
{worked}
}};

/// Appends `part` to `buffer` at `n.*`.
fn append(buffer: []u8, n: *usize, part: []const u8) void {{
    @memcpy(buffer[n.* .. n.* + part.len], part);
    n.* += part.len;
}}

/// The byte length of the UTF-8 character that starts at `s[i]`.
fn charLen(s: []const u8, i: usize) usize {{
    var j = i + 1;
    while (j < s.len and s[j] & 0xC0 == 0x80) j += 1;
    return j - i;
}}

test "example is valid and every constructor agrees" {{
    try expect({ex}, null);
    try std.testing.expect(isValid({ex}));
    const parsed = try Identifier.parse({ex});
    try expectCompact({ex}, parsed.value());
    try std.testing.expectEqualStrings({cex}, parsed.value());
    const again = try Identifier.parse(parsed.value());
    try std.testing.expect(parsed.eql(&again));
    var printed: [Identifier.capacity]u8 = undefined;
    try std.testing.expectEqualStrings({cex}, try std.fmt.bufPrint(&printed, "{{f}}", .{{parsed}}));
    try std.testing.expect({len(c.compact_example.encode("utf-8"))} <= Identifier.capacity);
}}

test "worked examples" {{
    for (worked) |w| {{
        try expect(w.value, w.want);
        try std.testing.expectEqual(w.want == null, isValid(w.value));
        if (Identifier.parse(w.value)) |parsed| {{
            try std.testing.expect(w.want == null);
            try expectCompact(w.value, parsed.value());
        }} else |err| {{
            try std.testing.expectEqual(w.want, ErrorKind.fromError(err));
        }}
    }}
}}

test "compact is idempotent" {{
    for (worked) |w| {{
        const once = try compactAlloc(std.testing.allocator, w.value);
        defer std.testing.allocator.free(once);
        try expectCompact(once, once);
        try expect(once, w.want);
    }}
}}

test "validation is total" {{
    const example = {ex};
    const replacements = [_][]const u8{{ "\\xc3\\xa9", "\\xe2\\x82\\xac", "\\xf0\\x9d\\x9f\\x98", "\\x00", "a", "Z", "-", " " }};
    const wide = [_][]const u8{{ "\\xc3\\xa9", "\\xc3\\x9f", "\\xc3\\x91", "\\xf0\\x9d\\x9f\\x98" }};
    var buffer: [512]u8 = undefined;
    var out: [512]u8 = undefined;
    var i: usize = 0;
    while (i < example.len) : (i += charLen(example, i)) {{
        const next = i + charLen(example, i);
        for (replacements) |r| {{
            var n: usize = 0;
            append(&buffer, &n, example[0..i]);
            append(&buffer, &n, r);
            append(&buffer, &n, example[next..]);
            _ = validate(buffer[0..n]);
            _ = compact(buffer[0..n], &out);
            _ = Identifier.parse(buffer[0..n]) catch {{}};
        }}
        // A two-byte or four-byte character in place of two characters.
        if (next < example.len) {{
            const after = next + charLen(example, next);
            for (wide) |r| {{
                var n: usize = 0;
                append(&buffer, &n, example[0..i]);
                append(&buffer, &n, r);
                append(&buffer, &n, example[after..]);
                _ = validate(buffer[0..n]);
            }}
        }}
    }}
    const units = [_][]const u8{{ "0", "9", "A", "\\xc3\\xa9", "\\xe2\\x82\\xac", "\\xc2\\xa7" }};
    for (0..40) |count| {{
        for (units) |unit| {{
            var n: usize = 0;
            for (0..count) |_| append(&buffer, &n, unit);
            _ = validate(buffer[0..n]);
            _ = compact(buffer[0..n], &out);
            _ = Identifier.parse(buffer[0..n]) catch {{}};
        }}
    }}
    // Long input, overlong/control bytes, and bytes that are not UTF-8 at all, are strings too.
    const long: [100000]u8 = @splat('9');
    _ = validate(&long);
    _ = validate("\\xff\\xfe");
    _ = compact("\\xff\\xfe", &out);
    for ([_][]const u8{{ "\\xc0\\xa0", "\\xe0\\x80\\xa0", "\\xf0\\x80\\x80\\xa0", "\\xed\\xa0\\x80", "\\xf4\\x90\\x80\\x80", "\\x00\\x01\\x1f\\x2f\\x80\\xff" }}) |edge| {{
        _ = validate(edge);
        _ = compact(edge, &out);
        _ = Identifier.parse(edge) catch {{}};
    }}
    _ = validate("");
}}

test "errors name the rule and never echo the input" {{
    try std.testing.expectEqual(ErrorKind.characters, validate({bad}).?);
    try std.testing.expectError(error.Characters, Identifier.parse({bad}));
    try std.testing.expectEqualStrings("the check digit or check letter does not match", ErrorKind.checksum.description());
    const kinds = [_]ErrorKind{{ .characters, .length, .checksum, .date, .structure }};
    for (kinds, 0..) |kind, i| {{
        try std.testing.expectEqual(i, @backingInt(kind));
        try std.testing.expect(kind.description().len > 0);
        try std.testing.expect(std.mem.indexOf(u8, kind.description(), "\\xc2\\xa7") == null);
        try std.testing.expectEqual(kind, ErrorKind.fromError(kind.toError()));
    }}
    try std.testing.expectEqual(0, @backingInt(ErrorKind.characters));
    try std.testing.expectEqual(4, @backingInt(ErrorKind.structure));
}}

test "compact of empty input" {{
    var out: [compactBufferLen(0)]u8 = undefined;
    try std.testing.expectEqualStrings("", compact("", &out));
    const empty = try compactAlloc(std.testing.allocator, "");
    defer std.testing.allocator.free(empty);
    try std.testing.expectEqual(0, empty.len);
}}

test "compactAlloc frees buffer when realloc fails" {{
    var failing = std.testing.FailingAllocator.init(std.testing.allocator, .{{ .fail_index = 0 }});
    try std.testing.expectError(error.OutOfMemory, compactAlloc(failing.allocator(), {ex}));

    const ShrinkFailAllocator = struct {{
        backing: std.mem.Allocator,
        allocated: bool = false,
        fn alloc(ctx: *anyopaque, len: usize, alignment: std.mem.Alignment, ret_addr: usize) ?[*]u8 {{
            const self: *@This() = @ptrCast(@alignCast(ctx));
            if (self.allocated) return null;
            self.allocated = true;
            return self.backing.rawAlloc(len, alignment, ret_addr);
        }}
        fn resize(_: *anyopaque, _: []u8, _: std.mem.Alignment, _: usize, _: usize) bool {{
            return false;
        }}
        fn remap(_: *anyopaque, _: []u8, _: std.mem.Alignment, _: usize, _: usize) ?[*]u8 {{
            return null;
        }}
        fn free(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, ret_addr: usize) void {{
            const self: *@This() = @ptrCast(@alignCast(ctx));
            self.backing.rawFree(memory, alignment, ret_addr);
        }}
        fn allocator(self: *@This()) std.mem.Allocator {{
            return .{{
                .ptr = self,
                .vtable = &.{{ .alloc = alloc, .resize = resize, .remap = remap, .free = free }},
            }};
        }}
    }};
    var shrink_fail = ShrinkFailAllocator{{ .backing = std.testing.allocator }};
    try std.testing.expectError(error.OutOfMemory, compactAlloc(shrink_fail.allocator(), {ex}));
}}
{extra_block}'''


def readme_tests(c):
    blocks = "\n\n".join(f"// README: {t}\n{b}" for t, b in tutorial(c))
    return f'''//! The README's code examples, run as tests so that the README cannot drift from the code.
//! Generated from the same snippets as the README. They import the package as a user would.

const std = @import("std");
const {ALIAS} = @import("{c.lib}");

{blocks}
'''


def build_zig(c):
    return f'''//! Build file for the {c.lib} package: `zig build test` runs the unit tests and the README
//! examples. Other packages get the module with `b.dependency("{c.lib}", ...).module("{c.lib}")`.

const std = @import("std");

pub fn build(b: *std.Build) void {{
    const target = b.standardTargetOptions(.{{}});
    const optimize = b.standardOptimizeOption(.{{}});

    // The library module, src/root.zig.
    const mod = b.addModule("{c.lib}", .{{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    }});

    const test_step = b.step("test", "Run the unit tests and the README examples");

    // The unit tests in src/root.zig.
    const unit_tests = b.addTest(.{{ .root_module = mod }});
    test_step.dependOn(&b.addRunArtifact(unit_tests).step);

    // The README examples, which import the module as a user would.
    const readme_tests = b.addTest(.{{
        .root_module = b.createModule(.{{
            .root_source_file = b.path("src/readme_test.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{{.{{ .name = "{c.lib}", .module = mod }}}},
        }}),
    }});
    test_step.dependOn(&b.addRunArtifact(readme_tests).step);
}}
'''


def build_zon(c):
    return f'''.{{
    .name = .{zon_name(c.lib)},
    .version = "{rs.VERSION}",
    .fingerprint = {fingerprint(zon_name(c.lib))}, // Changing this has security and trust implications.
    .minimum_zig_version = "{ZIG_VERSION}",
    .dependencies = .{{}},
    .paths = .{{
        "build.zig",
        "build.zig.zon",
        "src",
        "spec",
        "README.md",
        "LICENSE.md",
        "LICENSES",
    }},
}}
'''


def main():
    defs = lc.load_sections(HERE / "defs", "zig")
    helpers, order = lc.load_helpers(HERE / "helpers.zig")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-zig"
        c.zig_public = split_public(defs[name]["code"])[1]
        out = lc.package_dir(c.crate, "zig")
        L = lang(c)
        lc.write(out / "src" / "root.zig", source(c, defs[name], helpers, order))
        lc.write(out / "src" / "readme_test.zig", readme_tests(c))
        lc.write(out / "build.zig", build_zig(c))
        lc.write(out / "build.zig.zon", build_zon(c))
        lc.write(out / ".gitignore", "/zig-out/\n/.zig-cache/\n")
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("zig"))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} Zig packages")


if __name__ == "__main__":
    main()
