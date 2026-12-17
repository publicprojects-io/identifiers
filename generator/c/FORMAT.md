# C validator definitions

`<crate>/defs/c.c` are the C twins of `<crate>/defs/rust.rs` (and of the Go, Java, C# and
TypeScript defs): one section per Rust section, same order, same `// ==== name` header.
`generate_c.py` takes each library's names, documentation, example, compaction note and worked
examples from the **Rust** def, so the languages cannot drift; from the C def it takes only the
code and the extra tests. The section's code is pasted into `src/<lib>.c` after the helpers and
before the public API.

## Section shape

```c
// ==== nhs-number
static E validate_compact(const char *s, size_t n) {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    uint32_t d[10];
    digits_of(s, n, d);
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){10, 9, 8, 7, 6, 5, 4, 3, 2}, 9) % 11;
    uint32_t check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued.
    if (check == 10 || check != d[9]) {
        return E_CHECKSUM;
    }
    return E_OK;
}
// TESTS
static void test_rejects_a_wrong_check_digit(void) {
    // The last digit is one more than the check digit.
    expect("9434765918", E_CHECKSUM);
    // A valid number.
    expect("9434765919", E_OK);
}
```

## Names

- `E` is the result type and `E_OK`, `E_CHARACTERS`, `E_LENGTH`, `E_CHECKSUM`, `E_DATE`,
  `E_STRUCTURE` its values; the generator replaces them with the library's own
  (`<lib>_result`, `<LIB>_OK`, ...). Do not use a standalone word `E` for anything else in code
  (comments are left alone).
- `static E validate_compact(const char *s, size_t n)` receives the compact form: `n` bytes, and
  `s[n]` is NUL (but the bytes before it may contain NUL: never use `strlen` on `s`, use `n`).
  It returns `E_OK` when valid, otherwise exactly what the Rust `validate_compact` returns for
  the same input, for **every** input including non-ASCII and invalid UTF-8. It must never read
  out of bounds or overflow a signed integer (the tests run under ASan and UBSan).
- A Rust section that defines `fn compact` gets
  `static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size)`
  with identical results: `value` is `length` bytes (it may contain NUL bytes, do not stop at
  them). Build the result byte by byte with `emit(out, out_size, position, byte)`, which writes
  only when the byte fits (with room for the NUL), and return the **full** length of the compact
  form. Never write `out` directly, never write the terminating NUL (the caller does), and
  never allocate. Without `fn compact`, the generator adds the default one
  (`strip_separators(value, length, out, out_size)`).
- Every other function in the section is `static`, with the Rust name (snake_case). A name must
  not collide with a helper name below (a section-local helper named like a shared one would be
  pasted twice).
- A Rust `pub fn` (`luhn_check_passes`) becomes a public function: write a Doxygen comment
  `/** ... */` directly followed by a line starting `PUBLIC `, e.g.
  `PUBLIC bool luhn_check_passes(const char *value) {` (a NUL-terminated string; NULL must be
  handled, e.g. return false). The generator drops `PUBLIC`, prefixes the name with `<lib>_`
  everywhere (code and tests), and declares it, with the comment, in the header. To get the
  compact form inside it, use the generated `compact_view`:
  ```c
  char buf[COMPACT_STACK_BUFFER];
  size_t n;
  char *s = compact_view(value, strlen(value), buf, sizeof buf, &n);
  if (s == NULL) { return false; }
  bool ok = luhn_valid(s, n);
  if (s != buf) { free(s); }
  return ok;
  ```
  (`<stdlib.h>`, `<string.h>`, `<stdint.h>`, `<stdbool.h>` and `<stddef.h>` are included.)
- Carry over every explanatory `//` comment from the Rust section (`//` comments are fine in
  C11). Do not write a helper name followed by `(` inside a comment. Do not copy the Rust
  `// EXAMPLE:`, `// COMPACT:`, `// SHARED` lines or the `///` doc comment of `validate_compact`
  (they come from the Rust def).

## Porting from Rust

C strings here are bytes, exactly like Rust's `&str`, so port with byte semantics:

| Rust | C |
|---|---|
| `s.len()` | `n` |
| `s.as_bytes()[i]`, `b[i]` | `s[i]` (a `char`; compare as `(unsigned char)s[i]` for bytes >= 0x80) |
| `&s[a..b]` | `s + a, b - a` |
| `&s[a..]` | `s + a, n - a` |
| `s.chars().count()` | `char_count(s, n)` |
| `s.is_ascii()` | `is_ascii(s, n)` |
| `s.starts_with("756")` | `starts_with(s, n, "756")` |
| `s == "AB"`, `["BG", "GB"].contains(&&s[..2])` | `equals(s, 2, "BG") \|\| ...` |
| `b"ABGH".contains(&c)` | `byte_in(c, "ABGH")` |
| `c.is_ascii_digit()`, `c.is_ascii_uppercase()` | `is_digit(c)`, `is_upper_letter(c)` |
| `check_digits(s, &[9, 10])?` | `E r = check_digits(s, n, (const size_t[]){9, 10}, 2); if (r != E_OK) { return r; }` |
| `let d = digits_of(s);` (after a length check) | `uint32_t d[11]; digits_of(s, n, d);` |
| `weighted_sum(&d, &[..])` | `weighted_sum(d, nd, (const uint32_t[]){...}, nw)` |
| `number(&s[a..b])`, `field(..)`, `modulo(.., m)` | `number(s + a, b - a)` (`uint64_t`), `field(...)` (`uint32_t`), `modulo(s, n, m)` |
| `format!("{}{}", &s[0..6], &s[7..10])` | copy into a local `char buf[...]` (sized by the earlier length check) |
| `x.rem_euclid(m)` | `((x % m) + m) % m` on a signed type |
| closures `\|c: u8\| ...` | a small `static` function, or inline code |
| `matches!(c, b'H' \| b'M')` | `c == 'H' \|\| c == 'M'` |
| `u32` / `u64` / `i64` / `usize` | `uint32_t` / `uint64_t` / `int64_t` / `size_t` |

Rust slicing that would panic is always preceded in the Rust code by a length or character
check, and so must yours be: never index past `n`. Mind integer types: the build uses
`-Wconversion -Wsign-conversion -Werror`, so cast explicitly (`(uint32_t)`, `(size_t)`) where a
conversion is intended. Unsigned arithmetic wraps like Rust's release build; signed overflow is
undefined behaviour in C and is caught by UBSan, so keep Rust's types.

Shared helpers (from `generator/c/helpers.c`, copied in as needed; all ASCII byte tests):
`emit, strip_separators, is_digit, is_upper_letter, is_digits, is_upper, is_upper_alnum,
is_ascii, char_count, byte_in, starts_with, equals, check_digits, digits_of, number, field,
weighted_sum, modulo, luhn_valid, verhoeff_valid, is_calendar_date, is_month_day`. Each takes
`(const char *s, size_t n)` for a string. Do not edit helpers.c (ask the lead): write any other
helper as a `static` function in the section.

## Tests

Tests after `// TESTS` are `static void test_<rust_name>(void)` functions in the generated
`tests/test_<lib>.c`; `main` calls every function whose line starts `static void test_`. The
test file provides:

- `expect(value, want)`: asserts the result of `<lib>_validate(value)` (`E_OK` means valid);
- `expect_compact(value, "want")`: asserts the compact form;
- `CHECK(condition)`: records a failure when false (for `assert!(...)`);
- `<stdio.h>`, `<stdlib.h>`, `<string.h>`, `<stdbool.h>`, `<assert.h>`.

Port every Rust test in the section, with its comments, named after the Rust test. Values are
NUL-terminated C string literals (UTF-8 kept as is, or `\xNN` escapes; beware that a hex escape
swallows following hex digits: split the literal, `"\xc3\xa9" "1"`). A Rust test input that
contains `\0` cannot be a C string literal: use `CHECK(validate_n("94\0" "34765919", 10) == E_CHARACTERS)`
(`validate_n`, `is_valid_n` and `compact_n` get the library prefix in tests). Do not use the generated names
`test_example_is_valid_and_every_constructor_agrees`, `test_worked_examples`,
`test_compact_is_idempotent`, `test_compact_behaves_like_snprintf`, `test_validation_is_total`,
`test_errors_name_the_rule_and_never_echo_the_input`.

## Workflow

```sh
python3 -I generator/c/generate_c.py <slug-or-crate>...       # writes <crate>/implementations/c/
generator/c/check.sh $(python3 -I generator/lang_common.py c 1-europe.rs)
python3 -I generator/difftest_langs.py --lang c --work c-1 <slug-or-crate>...
```

`check.sh` builds with warnings as errors, runs the tests plain and under AddressSanitizer and
UndefinedBehaviorSanitizer, builds with CMake, checks the header standalone as C and C++, and
cleans up. `difftest_langs.py` compares the Rust crate and the C library on every generated input
(validate result and compact result).
