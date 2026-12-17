---
title: "Algorithm: Unique Labour Identification Code (CUIL) (Argentina)"
identifier: argentina-codigo-unico-de-identificacion-laboral
version: 0.1.0
status: accepted
---

# Algorithm: Unique Labour Identification Code (CUIL) (Argentina)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust) (validator `argentina-codigo-unico-de-identificacion-laboral`), and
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

Summary of the rules: Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [11])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 11, else report
   `Length`.
2. **Type prefix.** The first two characters `s[0..2]` must be one of `20`, `23`, `24`, `27`,
   `30`, `33`, `34`, else report `Structure`.
3. **Check digit.** Let `d = digits_of(s)`. Let `n = 11 - weighted_sum(d, [5, 4, 3, 2, 7, 6, 5,
   4, 3, 2]) mod 11` (the ten weights cover `d[0]` to `d[9]` only), a value from 1 to 11; a value
   of 11 becomes 0. If the check is 10 (no valid number exists for this prefix and DNI), or it
   differs from `d[10]`, report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                      # Characters, Length
    if s[0..2] not in ["20", "23", "24", "27", "30", "33", "34"]:
        report Structure                       # Structure
    d = digits_of(s)
    check = 11 - (weighted_sum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) mod 11)
    if check == 11:
        check = 0
    if check == 10 or check != d[10]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- A check of 10 is always `Checksum`, whatever the eleventh digit (AFIP issues such people a
  different prefix, 23 or 33, instead).
- Worked example: `20-12345678-6` compacts to `20123456786`; 2·5 + 0·4 + 1·3 + 2·2 + 3·7 + 4·6 +
  5·5 + 6·4 + 7·3 + 8·2 = 148; 148 mod 11 = 5; 11 - 5 = 6, matching the last digit.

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

The reference implementation is section `argentina-codigo-unico-de-identificacion-laboral` of `generator/defs/argentina-codigo-unico-de-identificacion-laboral/defs/rust.rs` in the Rust
generator, emitted as the crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust).
