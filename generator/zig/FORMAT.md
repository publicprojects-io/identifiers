# Zig validator definitions

`<crate>/defs/zig.zig` are the Zig twins of `<crate>/defs/rust.rs` (and of the C, C++ and Go
defs): one section per Rust section, same order, same `// ==== name` header. `generate_zig.py`
takes each package's names, documentation, example, compaction note and worked examples from the
**Rust** def, so the languages cannot drift; from the Zig def it takes only the code and the extra
tests. Each package is `<crate>/implementations/zig/` with the library in `src/root.zig` (module and
package name `<lib>`, the crate name with underscores; build.zig.zon cuts names to 32 bytes).
Toolchain: Zig 0.17.1.

## Section shape

```zig
// ==== nhs-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // ... every comment of the Rust section, in place ...
    const remainder = @mod(weightedSum(d, &.{ 10, 9, 8, 7, 6, 5, 4, 3, 2 }), 11);
    const check = if (remainder == 0) 0 else 11 - remainder;
    if (check == 10 or check != d[9]) return .checksum;
    // All rules passed.
    return null;
}
// PUBLIC
/// Optional: public functions, such as luhnCheckPasses (see below).
// TESTS
test "rejects_wrong_check_and_bad_date" {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    try expect("0101801239", .checksum);
    try expect("0101801238", null);
}
```

## Rules

- Only the `// ==== name` line is needed as a header. Do not copy the Rust `// EXAMPLE:`,
  `// COMPACT:`, `// SHARED` lines or the `///` doc comment of `validate_compact`.
- The code before `// PUBLIC` (or before `// TESTS`) is pasted into `src/root.zig` at file scope,
  after the helpers it uses. It must define:
  - `const max_compact_length: usize = N;` — the longest compact form (in bytes) that
    `validateCompact` can accept, read off the Rust length checks (at most 255). It sizes the
    inline buffer of `Identifier`. If it is too small, `Identifier.parse` panics on a valid value
    (the difftest checks parse on every input); do not make it needlessly large.
  - `fn validateCompact(s: []const u8) ?ErrorKind` — returns `null` when valid, otherwise
    `.characters`, `.length`, `.checksum`, `.date` or `.structure`: exactly what the Rust
    `validate_compact` returns for the same input, for **every** input including non-ASCII and
    invalid UTF-8. It must never panic: the tests run in Debug and ReleaseSafe, where integer
    overflow, out-of-bounds indexing, `@intCast` of a value that does not fit and `unreachable`
    all panic. `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets
  `fn compactUnchecked(value: []const u8, out: []u8) []u8` with identical results: it writes the
  compact form into `out` (which holds `value.len + compact_growth` bytes) and returns
  `out[0..n]`. It must not allocate. If the compact form can be **longer** than the input (Costa
  Rica pads parts with zeros), also define `const compact_growth: usize = K;` with the most
  bytes it can grow by; otherwise the generator adds `compact_growth = 0`. Without a custom
  compact, the generator adds `compactUnchecked` returning `stripSeparators(value, out)`.
- Other private functions and constants keep Rust's names in Zig style: functions camelCase
  (`letters_then_digits` → `lettersThenDigits`), constants snake_case. A name must not clash with
  a helper, with the generated names (`std`, `ErrorKind`, `ParseError`, `validate`, `isValid`,
  `compact`, `compactAlloc`, `compactBufferLen`, `Identifier`, `withCompact`, `validateInto`,
  `stack_buffer_len`, `expect`, `expectCompact`, `WorkedExample`, `worked`, `append`, `charLen`)
  — and Zig forbids a local variable or parameter that **shadows** any file-scope name, so do
  not call a local `number`, `field`, `compact`, `worked`, `append`, `check`... if a function of
  that name exists in the generated file (rename the local: `num`, `fld`, `chk`).
- Zig rejects unused locals and parameters (write `_ = x;` or name a parameter `_`), and `var`
  that is never mutated (use `const`).
- A Rust `pub fn` (`luhn_check_passes`) goes after a `// PUBLIC` line as `pub fn luhnCheckPasses`
  with a `///` doc comment carried over from the Rust. It gets the compact form of an input of
  any length without allocating through `withCompact`:
  ```zig
  pub fn luhnCheckPasses(value: []const u8) bool {
      // Strip the dashes, then run the standard Luhn check over all eleven digits.
      return withCompact(value, bool, {}, struct {
          fn f(_: void, s: []const u8) bool {
              return luhnValid(s);
          }
      }.f);
  }
  ```
- Carry over every explanatory `//` comment from the Rust section. Do not write a helper name
  followed by `(` inside a comment (the generator would copy that helper in).

## Shared helpers (generator/zig/helpers.zig; copied in as used; do not edit)

All ASCII byte tests, numbers `i64` (like Go's `int`), no allocation:
`stripSeparators(value, out) []u8`, `isAsciiDigit(c)`, `isAsciiUpper(c)`, `isAsciiLower(c)`,
`digitValue(c) i64` (`c - '0'`), `isDigits(s)`, `isUpper(s)`, `isUpperAlnum(s)`,
`checkDigits(s, &.{9, 10}) ?ErrorKind`, `digitsOf(s, &buf) []i64` (fills
`min(s.len, buf.len)` digits into a caller array `var buf: [N]i64 = undefined;`),
`number(s) i64` (saturating), `field(s) i64`, `weightedSum(digits, &.{...}) i64` (over the
shorter of the two), `modulo(s, n) i64`, `luhnValid(s)`, `verhoeffValid(s)`,
`isCalendarDate(y, m, d)`, `isMonthDay(m, d)`, `charCount(s) usize` (code points, as Rust's
`s.chars().count()`), `isAscii(s)`, `startsWith(s, prefix)`, `eql(a, b)`,
`oneOf(x, &.{1, 2}) bool`, `oneOfStr(s, &.{ "AB", "CD" }) bool`, `byteIn(c, "ABGH") bool`.
`std` is imported, so `std.mem.indexOfScalar`, `std.mem.eql`, `std.mem.trim` and friends are
available too. A helper only one section needs is written in that section.

## Porting from Rust (byte semantics)

A `[]const u8` is bytes, exactly like Rust's `&str`, so port from the Rust with byte semantics
(the C++ twin in `<crate>/defs/cpp.cpp` and the Go twin have the same model, one integer type,
and are the easiest port sources; but where they differ, the Rust is right). Rust's
`chars().count()` is a UTF-8 code-point count (`charCount`). Some validators treat non-ASCII
input specially (for example Mexico CURP, Finland, Hong Kong, Liechtenstein, Costa Rica): follow
the Rust code exactly, never a rule of thumb.

| Rust | Zig |
|---|---|
| `s.len()` | `s.len` |
| `s.as_bytes()[i]`, `b[i]` | `s[i]` (`u8`) |
| `&s[a..b]`, `&s[a..]` | `s[a..b]`, `s[a..]` |
| `s.chars().count()` | `charCount(s)` |
| `s == "AB"`, `s.starts_with("75")` | `eql(s, "AB")`, `startsWith(s, "75")` |
| `["BG", "GB"].contains(&&s[..2])` | `oneOfStr(s[0..2], &.{ "BG", "GB" })` |
| `b"ABGH".contains(&c)`, `matches!(c, b'H' \| b'M')` | `byteIn(c, "ABGH")`, `c == 'H' or c == 'M'` |
| `check_digits(s, &[9, 10])?` | `if (checkDigits(s, &.{ 9, 10 })) \|e\| return e;` |
| `Err(E::Date)`, `Ok(())` | `return .date;`, `return null;` |
| `let d = digits_of(s);` (after a length check) | `var buf: [11]i64 = undefined; const d = digitsOf(s, &buf);` |
| `x % m` (non-negative values), `x.rem_euclid(m)` | `@mod(x, m)` (for i64, `%` is a compile error) |
| `x / m` | `@divTrunc(x, m)` (or `@divFloor`) |
| `u32`/`u64`/`usize` arithmetic | `i64` (indexes `usize`; convert with `@intCast(x)`, which panics if it does not fit) |
| `u32::from(b - b'0')` | `digitValue(b)` |
| `format!("{}{}", &s[0..6], &s[7..10])` | copy into a local `var tmp: [N]u8 = undefined;` (sized by an earlier length check) |
| `s.to_ascii_uppercase()` etc. | a local buffer and `std.ascii.toUpper` per byte |
| closures | a small file-scope function, or inline code |
| `const T: [u8; 4] = [...]` | `const t = [_]u8{ ... };` |

Zig 0.17 differences from older Zig you may remember: array repetition `**` is gone (use
`@splat`, e.g. `const long: [100]u8 = @splat('9');`), `@intFromEnum`/`@enumFromInt` are now
`@backingInt`/`@fromBackingInt` (zig fmt rewrites them). Integer literals are `comptime_int`; a
`const x = if (c) 0 else 11 - r;` takes `r`'s type. Mixing `usize` and `i64` needs `@intCast`.

## Tests

Tests after `// TESTS` are Zig `test "<rust_test_name>" { ... }` blocks, one per Rust test, named
exactly like the Rust test function, with its comments. They are in `src/root.zig`, and can use:

- `try expect(value, want)`: asserts `validate(value)` (`null` means valid);
- `try expectCompact(value, "want")`: asserts the compact form;
- `try std.testing.expect(cond)` for `assert!(...)`; anything else from `std.testing`.

Values are Zig string literals: UTF-8 text is fine as is, other bytes `\xNN` (exactly two hex
digits, so it cannot swallow a following digit), NUL `\x00`. Do not reuse the generated test
names (`example is valid and every constructor agrees`, `worked examples`, `compact is
idempotent`, `validation is total`, `errors name the rule and never echo the input`, `compact of
empty input`).

## Workflow

```sh
python3 -I generator/zig/generate_zig.py <slug-or-crate>...      # writes <crate>/implementations/zig/
generator/zig/check.sh $(python3 -I generator/lang_common.py zig 1-europe.rs)
python3 -I generator/difftest_langs.py --lang zig --work zig-1 <slug-or-crate>...
```

`check.sh` runs `zig fmt --check`, then `zig build test` in Debug and ReleaseSafe, with a shared
global cache, and removes `zig-out` and `.zig-cache`. Run `zig fmt` on a generated
`src/root.zig` to see how a def should be formatted (then fix the def, not the output). The
difftest builds one ReleaseSafe program importing every package, and also checks that
`Identifier.parse` agrees with `validate` and `compact` (`PARSE-DISAGREES` otherwise).
