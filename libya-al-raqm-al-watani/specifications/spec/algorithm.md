---
title: "Algorithm: National Number (Libya)"
identifier: libya-al-raqm-al-watani
version: 0.1.0
status: accepted
---

# Algorithm: National Number (Libya)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust) (validator `libya-al-raqm-al-watani`), and
its comments; an implementation that follows it gives the same result as the Rust crate for every
input ([REQ-11](requirements.md#req-11)).

## Conventions

- Strings are sequences of characters (Unicode scalar values). `len(s)` is the number of
  **bytes** of the UTF-8 encoding of `s`; once a step has established that `s` is all ASCII,
  bytes and characters coincide. Where a length is measured before the ASCII check, the steps
  say so.
- Positions are 0-based. `s[i]` is the character at position `i`; `s[a..b]` is the characters
  at positions `a` to `b - 1`; `s[a..]` runs to the end.
- `report K` stops and returns the error kind `K`; `accept` stops and returns success. `x mod n`
  is the non-negative remainder. Integer arithmetic is exact unless a step says otherwise.
- `code(c)` is the code point of a character; `utf8(s)` is the sequence of bytes of the UTF-8
  encoding of `s`. Character tests are ASCII-only: a digit is `0`-`9`,
  an upper-case letter is `A`-`Z`, and no other Unicode digit or letter qualifies.
- Helpers called by name are defined in [Helpers](#helpers) at the end.

## Overview

```text
function validate(value):
    return validate_compact(compact(value))

function is_valid(value):
    return validate(value) is success
```

Normalization: `compact(value) = strip_separators(value)`: every space, full stop `.`, hyphen-minus `-` and solidus `/` is removed; nothing else is touched. See [strip_separators](#strip_separators).

Summary of the rules: Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

The check digit has no published algorithm, so no checksum is applied.

1. **Characters and length.** `check_digits(s, [12])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 12, else report
   `Length`.
2. **Sex digit.** `s[0]` must be `1` (male) or `2` (female), else report `Structure`.
3. **Year of birth.** `field(s[1..5])` must be 1900 to 2099 inclusive, else report `Structure`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [12])                      # Characters, Length
    if s[0] not in {"1", "2"}:
        report Structure                       # Structure
    if not (1900 <= field(s[1..5]) <= 2099):
        report Structure                       # Structure
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- The year is only range-checked; it is not compared with today's date, and no `Date` error is
  ever reported.
- Positions 5-10 are the serial and position 11 the unverified check digit.

## Helpers

The shared helpers this algorithm uses, with the same names and meaning as in the reference
implementation.

### strip_separators

`strip_separators(value) -> string`

The value with every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` removed. Every
other character, including other whitespace and non-ASCII characters, is kept in order.

```text
function strip_separators(value):
    out = ""
    for each character c of value:
        if c is not one of ' ', '.', '-', '/':
            out = out + c
    return out
```

### is_digits

`is_digits(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit `0`-`9`.

```text
function is_digits(s):
    return len(s) > 0 and every character of s is in '0'..'9'
```

### check_digits

`check_digits(s, lengths) -> success or error`

Reports `Characters` unless `is_digits(s)` (so the empty string and any non-ASCII character
report `Characters`), then `Length` unless `len(s)` is one of `lengths`. Because the character
test comes first, the length is only ever measured on an all-ASCII string.

```text
function check_digits(s, lengths):
    if not is_digits(s):
        report Characters
    if len(s) is not in lengths:
        report Length
    succeed
```

### number

`number(s) -> unsigned 64-bit integer`

The decimal value of an all-digit string. The computation saturates: a value above
2^64 - 1 (18446744073709551615) gives 2^64 - 1 instead of overflowing. Each byte `b` contributes
`(b - 48) mod 256`, as in `digits_of`; for an all-digit string that is its digit value.

```text
function number(s):
    n = 0
    for each byte b of utf8(s):
        n = min(n * 10, 2^64 - 1)                     # saturating multiply
        n = min(n + (b - 48) mod 256, 2^64 - 1)       # saturating add
    return n
```

### field

`field(s) -> unsigned 32-bit integer`

The decimal value of a short all-digit field (a day, a month, a year): `number(s)`, or
2^32 - 1 (4294967295) when that does not fit in 32 bits.

```text
function field(s):
    n = number(s)
    return n if n <= 2^32 - 1 else 2^32 - 1
```

## Source

The reference implementation is section `libya-al-raqm-al-watani` of `generator/defs/libya-al-raqm-al-watani/defs/rust.rs` in the Rust
generator, emitted as the crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust).
