---
title: "Algorithm: National Identity Card Number (Liechtenstein)"
identifier: liechtenstein-national-identity-card-number
version: 0.1.0
status: accepted
---

# Algorithm: National Identity Card Number (Liechtenstein)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust) (validator `liechtenstein-national-identity-card-number`), and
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

Summary of the rules: Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: no check digit is published, so no checksum is
applied. Two layouts are accepted: two upper-case letters and eight digits (the published
format) or two letters and nine digits (the published example `ID022143586`).

1. **Layout 2+8.** Run `letters_then_digits(s, 2, 8)`. If it accepts, accept.
2. **Layout 2+9.** Otherwise run `letters_then_digits(s, 2, 9)` and return its result: accept,
   or report the `Characters`, `Length` or `Structure` it reports. The error of the first
   attempt is discarded.
3. Accept.

### letters_then_digits

`letters_then_digits(s, letters, digits)` checks that `s` is exactly `letters` upper-case
letters followed by `digits` digits, in this order:

1. `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case letters), else
   report `Characters`.
2. `len(s)` must equal `letters + digits`, else report `Length` (`s` is ASCII after the first
   rule, so this counts characters).
3. `is_upper(s[0..letters])` and `is_digits(s[letters..])` must both hold, else report
   `Structure`.

```text
function letters_then_digits(s, letters, digits):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != letters + digits:
        report Length                                          # Length
    if not (is_upper(s[..letters]) and is_digits(s[letters..])):
        report Structure                                       # Structure
    accept
```

## Pseudocode

```text
function validate_compact(s):
    if letters_then_digits(s, 2, 8) accepts:
        accept
    letters_then_digits(s, 2, 9)                               # Characters, Length, Structure
    accept
```

## Notes

- Because only the second attempt's error is reported, a ten-character value with a letter
  or digit out of place (for example `ID0221435A`) is reported as `Length` (it is not eleven characters long), not `Structure`.
  An eleven-character value with a misplaced character is `Structure`; any length other than
  10 or 11 is `Length`.
- Lower-case letters and non-ASCII characters are `Characters` in both attempts.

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

### is_upper

`is_upper(s) -> boolean`

True when `s` is non-empty and every character is an ASCII upper-case letter `A`-`Z`.

```text
function is_upper(s):
    return len(s) > 0 and every character of s is in 'A'..'Z'
```

### is_upper_alnum

`is_upper_alnum(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit or an ASCII upper-case letter.

```text
function is_upper_alnum(s):
    return len(s) > 0 and every character of s is in '0'..'9' or 'A'..'Z'
```

## Source

The reference implementation is section `liechtenstein-national-identity-card-number` of `generator/defs/liechtenstein-national-identity-card-number/defs/rust.rs` in the Rust
generator, emitted as the crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust).
