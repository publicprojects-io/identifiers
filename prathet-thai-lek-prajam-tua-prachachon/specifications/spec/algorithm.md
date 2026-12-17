---
title: "Algorithm: National Identification Number (Thailand)"
identifier: prathet-thai-lek-prajam-tua-prachachon
version: 0.1.0
status: accepted
---

# Algorithm: National Identification Number (Thailand)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust) (validator `prathet-thai-lek-prajam-tua-prachachon`), and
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

Summary of the rules: Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [13])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 13, else report
   `Length`.
2. **Check digit.** Let `d = digits_of(s)` and
   `sum = weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])` (the first twelve digits).
   The check `(11 - sum mod 11) mod 10` (so 10 becomes 0 and 11 becomes 1) must equal `d[12]`,
   else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                      # Characters, Length
    d = digits_of(s)
    sum = weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    if (11 - (sum mod 11)) mod 10 != d[12]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- The first digit (person category) is not checked.
- Worked example: `1-1017-00203-51-4` compacts to `1101700203514`; the first twelve digits
  1 1 0 1 7 0 0 2 0 3 5 1 weighted 13 down to 2 sum to 139; 139 mod 11 = 7; (11 - 7) mod 10 = 4,
  matching the thirteenth digit.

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

### digits_of

`digits_of(s) -> list of integers`

The value 0-9 of each character of an all-digit string, in order. Precisely, for each UTF-8
byte `b` of `s` the value is `(b - 48) mod 256`: meaningful for the digits `0`-`9`, and for an
ASCII letter its distance from `0` (`A` gives 17).

```text
function digits_of(s):
    return [(b - 48) mod 256 for each byte b of utf8(s)]
```

### weighted_sum

`weighted_sum(digits, weights) -> integer`

The sum of `digits[i] * weights[i]` over as many positions as there are weights (or digits,
if fewer).

```text
function weighted_sum(digits, weights):
    total = 0
    for i from 0 to min(len(digits), len(weights)) - 1:
        total = total + digits[i] * weights[i]
    return total
```

## Source

The reference implementation is section `prathet-thai-lek-prajam-tua-prachachon` of `generator/defs/prathet-thai-lek-prajam-tua-prachachon/defs/rust.rs` in the Rust
generator, emitted as the crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust).
