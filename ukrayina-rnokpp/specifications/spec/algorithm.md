---
title: "Algorithm: Taxpayer Registration Card Number (RNOKPP) (Ukraine)"
identifier: ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
version: 0.1.0
status: accepted
---

# Algorithm: Taxpayer Registration Card Number (RNOKPP) (Ukraine)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`ukrayina-rnokpp`](https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/rust) (validator `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv`), and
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

Summary of the rules: Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [10])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 10, else report
   `Length`. The birth date encoded in the first five digits is not checked.
2. **Check digit.** Let `d = digits_of(s)`. Compute the signed sum of the first nine digits
   times the weights -1 5 7 9 4 6 10 5 7 (the first weight is negative, so the sum can be
   negative). Take `sum mod 11` as the non-negative remainder (0 to 10), then `mod 10` (so 10
   becomes 0). The result must equal `d[9]`, else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                      # Characters, Length
    d = digits_of(s)
    weights = [-1, 5, 7, 9, 4, 6, 10, 5, 7]
    sum = 0                                    # signed integer
    for i from 0 to 8:
        sum = sum + d[i] * weights[i]
    if (sum mod 11) mod 10 != d[9]:            # mod is the non-negative remainder
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- The sum is negative only when the first digit outweighs the rest (for example `9000000000`:
  sum -9, -9 mod 11 = 2, so the check digit must be 2). Use a non-negative remainder (Euclidean
  modulo), not a truncating `%`.
- Worked example: `3006321856`: -3 + 0 + 0 + 54 + 12 + 12 + 10 + 40 + 35 = 160; 160 mod 11 = 6;
  6 mod 10 = 6, matching the tenth digit.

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

## Source

The reference implementation is section `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv` of `generator/defs/ukrayina-rnokpp/defs/rust.rs` in the Rust
generator, emitted as the crate [`ukrayina-rnokpp`](https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/rust).
