---
title: "Algorithm: PhilSys Card Number (PCN) (Philippines)"
identifier: pilipinas-philsys-card-number
version: 0.1.0
status: accepted
---

# Algorithm: PhilSys Card Number (PCN) (Philippines)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`pilipinas-philsys-card-number`](https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/rust) (validator `pilipinas-philsys-card-number`), and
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

Summary of the rules: Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: the PhilSys Card Number encodes nothing about the
holder and no check digit is published, so no checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 16, else report `Length`. This is
   `check_digits(s, [16])`.
2. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [16])                                     # Characters, Length
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string. Any string of 16 ASCII digits is accepted.
- The written form `NNNN-NNNN-NNNN-NNNN` compacts to the sixteen digits. A twelve-digit value
  (such as the confidential PhilSys Number) is `Length`.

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

The reference implementation is section `pilipinas-philsys-card-number` of `generator/defs/pilipinas-philsys-card-number/defs/rust.rs` in the Rust
generator, emitted as the crate [`pilipinas-philsys-card-number`](https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/rust).
