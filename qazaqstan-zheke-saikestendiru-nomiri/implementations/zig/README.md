# qazaqstan-zheke-saikestendiru-nomiri-with-zig

Validate the **Individual Identification Number (IIN)** of **Kazakhstan** — Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) (Қазақстан (Qazaqstan)) — in Zig.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Zig twin of the Rust crate [`qazaqstan-zheke-saikestendiru-nomiri`](https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Where to find it:** Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Add the package to your `build.zig.zon` under the name `qazaqstan_zheke_saikestendiru_nomiri`:

```sh
zig fetch --save=qazaqstan_zheke_saikestendiru_nomiri https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/releases/download/implementations/zig/v0.1.1/qazaqstan-zheke-saikestendiru-nomiri-with-zig-0.1.1.tar.gz
```

Then import its module in `build.zig`:

```zig
const dep = b.dependency("qazaqstan_zheke_saikestendiru_nomiri", .{ .target = target, .optimize = optimize });
exe.root_module.addImport("qazaqstan_zheke_saikestendiru_nomiri", dep.module("qazaqstan_zheke_saikestendiru_nomiri"));
```

The package needs Zig 0.17.1 or later and only the standard library. Import it as `const id = @import("qazaqstan_zheke_saikestendiru_nomiri");`.

## Quick start

```zig
const id = @import("qazaqstan_zheke_saikestendiru_nomiri");

// A well-formed value passes.
_ = id.validate("950101300016"); // null
_ = id.isValid("950101300016"); // true

// A malformed value fails with the rule it broke.
_ = id.validate("§50101300016"); // .characters
```

## Tutorial

### 1. Validate what the user typed

```zig
const std = @import("std");
const id = @import("qazaqstan_zheke_saikestendiru_nomiri");

test "validate what the user typed" {
    const typed = "950101300016";
    if (id.validate(typed)) |kind| {
        // A rule is broken: `kind` names it, and `kind.description()` describes it.
        std.debug.print("rejected: {s}\n", .{kind.description()});
        return error.TestUnexpectedResult;
    }
    // No rule is broken: accept the value.
    try std.testing.expect(id.isValid(typed));
}
```

### 2. Tell the user what is wrong

```zig
const std = @import("std");
const id = @import("qazaqstan_zheke_saikestendiru_nomiri");

fn message(kind: id.ErrorKind) []const u8 {
    return switch (kind) {
        .characters => "This number contains characters that are not allowed.",
        .length => "This number has the wrong number of characters.",
        .checksum => "This number looks mistyped: its check digit does not match.",
        .date => "The date of birth in this number is not a real date.",
        .structure => "This number does not follow the issuing rules.",
    };
}

test "tell the user what is wrong" {
    const kind = id.validate("§50101300016") orelse return error.TestUnexpectedResult;
    try std.testing.expectEqualStrings("This number contains characters that are not allowed.", message(kind));
}
```

### 3. Keep the validated value

```zig
const std = @import("std");
const id = @import("qazaqstan_zheke_saikestendiru_nomiri");

test "keep the validated value" {
    const parsed = try id.Identifier.parse("950101300016");
    try std.testing.expectEqualStrings("950101300016", parsed.value());
    try std.testing.expectEqual(12, parsed.value().len);
}
```

### 4. Normalize before storing

```zig
const std = @import("std");
const id = @import("qazaqstan_zheke_saikestendiru_nomiri");

test "normalize before storing" {
    const typed = "950101300016";
    var buffer: [id.compactBufferLen(typed.len)]u8 = undefined;
    try std.testing.expectEqualStrings("950101300016", id.compact(typed, &buffer));

    // Or let an allocator size the buffer.
    const owned = try id.compactAlloc(std.testing.allocator, typed);
    defer std.testing.allocator.free(owned);
    try std.testing.expectEqualStrings("950101300016", owned);
}
```

### 5. Check many values at once

```zig
const std = @import("std");
const id = @import("qazaqstan_zheke_saikestendiru_nomiri");

test "check many values at once" {
    const inputs = [_][]const u8{ "950101300016", "§50101300016", "" };
    var accepted: usize = 0;
    var problems: usize = 0;
    for (inputs) |input| {
        if (id.isValid(input)) {
            accepted += 1;
        } else {
            problems += 1;
        }
    }
    try std.testing.expectEqual(1, accepted);
    try std.testing.expectEqual(2, problems);
}
```

### 6. Catch an invalid value

```zig
const std = @import("std");
const id = @import("qazaqstan_zheke_saikestendiru_nomiri");

test "catch an invalid value" {
    if (id.Identifier.parse("§50101300016")) |_| {
        return error.TestUnexpectedResult;
    } else |err| {
        try std.testing.expectEqual(error.Characters, err);
        const kind = id.ErrorKind.fromError(err);
        try std.testing.expectEqual(id.ErrorKind.characters, kind);
        try std.testing.expectEqualStrings("characters that cannot appear in this identifier", kind.description());
    }
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `950101300016` | `null` |
| `850101701234` | `.structure` |
| `851301501234` | `.date` |
| `8501015012` | `.length` |
| `050101300016` | `.checksum` |
| `§50101300016` | `.characters` |

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Validation rules

Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§50101300016` |
| `.length` | too few or too many characters once separators are removed | `8501015012` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `850101701234` |
| `.date` | the embedded date of birth is not a real calendar date | `851301501234` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `050101300016` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: []const u8) ?ErrorKind` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `isValid(value: []const u8) bool` | Check a value when only yes or no matters. |
| `compact(value: []const u8, out: []u8) []u8` | The normalized form that is validated and stored, written into a caller buffer of at least `compactBufferLen(value.len)` bytes. |
| `compactBufferLen(len: usize) usize` | The buffer size `compact` needs for a value of `len` bytes (usable at comptime). |
| `compactAlloc(allocator, value) ![]u8` | The compact form in memory from `allocator`; the caller frees it. |
| `Identifier` | A validated value in a fixed inline buffer: `parse` (returns `ParseError!Identifier`), `value`, `eql`, and `format` for `{f}`. |
| `ErrorKind` | `.characters`, `.length`, `.checksum`, `.date`, `.structure`; `description()` gives a fixed description, `toError()` and `fromError()` convert to and from `ParseError`. |
| `ParseError` | `error{Characters, Length, Checksum, Date, Structure}`, returned by `Identifier.parse`. |

Every function is total over byte strings and never allocates, except `compactAlloc`, and `validate`, `isValid`, `Identifier.parse` for input longer than 256 bytes, which take a temporary buffer from `std.heap.page_allocator` (and panic only if memory is exhausted, as the Rust crate aborts). The input is read as bytes, as Rust reads a `&str`; UTF-8 is expected but never required. Full documentation is in the doc comments of `src/root.zig`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **One file.** The library is `src/root.zig`, with no dependencies beyond the Zig standard library and no global state.
- **Checked.** `zig fmt --check`, and the tests in Debug and ReleaseSafe, where any integer overflow or out-of-bounds access is caught; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `qazaqstan-zheke-saikestendiru-nomiri` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
zig build test                          # unit tests, worked examples and the README examples
zig build test -Doptimize=ReleaseSafe
zig fmt --check .
```

## References

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- [Specification](spec/index.md)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
