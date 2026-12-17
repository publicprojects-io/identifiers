---
title: "Algorithm: Identity Card Number (Ecuador)"
identifier: ecuador-cedula-de-identidad
version: 0.1.0
status: accepted
---

# Algorithm: Identity Card Number (Ecuador)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust) (validator `ecuador-cedula-de-identidad`), and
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

Summary of the rules: Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [10])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 10, else report
   `Length`.
2. **Province and third digit.** Let `d = digits_of(s)` and `province = field(s[0..2])`. The
   province must be 1 to 24 or exactly 30, and the third digit `d[2]` must be at most 5; if
   either fails, report `Structure`.
3. **Check digit.** For each of the first nine digits `d[i]` (`i` from 0 to 8), multiply by 2
   when `i` is even and by 1 when `i` is odd; if the product exceeds 9, subtract 9. Sum the
   results. The check `(10 - sum mod 10) mod 10` must equal `d[9]`, else report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                      # Characters, Length
    d = digits_of(s)
    province = field(s[0..2])
    if not (1 <= province <= 24 or province == 30) or d[2] > 5:
        report Structure                       # Structure
    sum = 0
    for i from 0 to 8:
        product = d[i] * (2 if i mod 2 == 0 else 1)
        if product > 9:
            product = product - 9
        sum = sum + product
    if (10 - (sum mod 10)) mod 10 != d[9]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- Province 00 and 25 to 29, 31 to 99 are `Structure`; a third digit of 6 to 9 is `Structure`.
- Worked example: `1710034065` has province 17 and third digit 1. The first nine digits
  1 7 1 0 0 3 4 0 6 become 2 7 2 0 0 3 8 0 3 (6·2 = 12 loses 9), summing to 25; the check is
  (10 - 5) mod 10 = 5, which equals the tenth digit, so it is accepted.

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

The reference implementation is section `ecuador-cedula-de-identidad` of `generator/defs/ecuador-cedula-de-identidad/defs/rust.rs` in the Rust
generator, emitted as the crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust).
