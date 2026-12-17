# malaysia-kad-pengenalan-with-zig

Validate the **MyKad Number (NRIC)** of **Malaysia** — Nombor Kad Pengenalan (MyKad) (Malaysia) — in Zig.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Zig twin of the Rust crate [`malaysia-kad-pengenalan`](https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

| | |
|---|---|
| Country | Malaysia, ISO 3166 code `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Add the package to your `build.zig.zon` under the name `malaysia_kad_pengenalan`:

```sh
zig fetch --save=malaysia_kad_pengenalan https://github.com/publicprojects-io/malaysia-kad-pengenalan/releases/download/implementations/zig/v0.1.1/malaysia-kad-pengenalan-with-zig-0.1.1.tar.gz
```

Then import its module in `build.zig`:

```zig
const dep = b.dependency("malaysia_kad_pengenalan", .{ .target = target, .optimize = optimize });
exe.root_module.addImport("malaysia_kad_pengenalan", dep.module("malaysia_kad_pengenalan"));
```

The package needs Zig 0.17.1 or later and only the standard library. Import it as `const id = @import("malaysia_kad_pengenalan");`.

## Quick start

```zig
const id = @import("malaysia_kad_pengenalan");

// A well-formed value passes.
_ = id.validate("800101-14-5678"); // null
_ = id.isValid("800101-14-5678"); // true

// A malformed value fails with the rule it broke.
_ = id.validate("§00101-14-5678"); // .characters
```

## Tutorial

### 1. Validate what the user typed

```zig
const std = @import("std");
const id = @import("malaysia_kad_pengenalan");

test "validate what the user typed" {
    const typed = "800101-14-5678";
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
const id = @import("malaysia_kad_pengenalan");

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
    const kind = id.validate("§00101-14-5678") orelse return error.TestUnexpectedResult;
    try std.testing.expectEqualStrings("This number contains characters that are not allowed.", message(kind));
}
```

### 3. Keep the validated value

```zig
const std = @import("std");
const id = @import("malaysia_kad_pengenalan");

test "keep the validated value" {
    const parsed = try id.Identifier.parse("800101-14-5678");
    try std.testing.expectEqualStrings("800101145678", parsed.value());
    try std.testing.expectEqual(12, parsed.value().len);
}
```

### 4. Normalize before storing

```zig
const std = @import("std");
const id = @import("malaysia_kad_pengenalan");

test "normalize before storing" {
    const typed = "800101-14-5678";
    var buffer: [id.compactBufferLen(typed.len)]u8 = undefined;
    try std.testing.expectEqualStrings("800101145678", id.compact(typed, &buffer));

    // Or let an allocator size the buffer.
    const owned = try id.compactAlloc(std.testing.allocator, typed);
    defer std.testing.allocator.free(owned);
    try std.testing.expectEqualStrings("800101145678", owned);
}
```

### 5. Check many values at once

```zig
const std = @import("std");
const id = @import("malaysia_kad_pengenalan");

test "check many values at once" {
    const inputs = [_][]const u8{ "800101-14-5678", "§00101-14-5678", "" };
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
const id = @import("malaysia_kad_pengenalan");

test "catch an invalid value" {
    if (id.Identifier.parse("§00101-14-5678")) |_| {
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
| `800101-14-5678` | `null` |
| `801301-14-5678` | `.date` |
| `800431-14-5678` | `.date` |
| `800101-14-567` | `.length` |
| `800101-14-567x` | `.characters` |
| `990229-14-5678` | `null` |
| `800230-14-5678` | `.date` |
| `§00101-14-5678` | `.characters` |

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Validation rules

Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101-14-567x` |
| `.length` | too few or too many characters once separators are removed | `800101-14-567` |
| `.date` | the embedded date of birth is not a real calendar date | `801301-14-5678` |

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
- **Same as Rust.** Results match the Rust crate `malaysia-kad-pengenalan` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
zig build test                          # unit tests, worked examples and the README examples
zig build test -Doptimize=ReleaseSafe
zig fmt --check .
```

## References

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- [Specification](spec/index.md)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
