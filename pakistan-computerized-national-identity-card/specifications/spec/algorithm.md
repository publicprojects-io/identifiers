---
title: "Algorithm: Computerized National Identity Card Number (CNIC) (Pakistan)"
identifier: pakistan-computerized-national-identity-card
version: 0.1.0
status: accepted
---

# Algorithm: Computerized National Identity Card Number (CNIC) (Pakistan)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust) (validator `pakistan-computerized-national-identity-card`), and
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

Summary of the rules: Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

There is no check digit, so no checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **Province.** `s[0]` must be `1` to `7`, else report `Structure`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    if not ("1" <= s[0] <= "7"):
        report Structure                                       # Structure
    accept
```

## Notes

- The final digit (odd male, even female) and the rest of the locality and family number are
  not checked.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.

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

## Source

The reference implementation is section `pakistan-computerized-national-identity-card` of `generator/defs/pakistan-computerized-national-identity-card/defs/rust.rs` in the Rust
generator, emitted as the crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust).
