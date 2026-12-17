---
title: "Algorithm: National Identification Card Number (Taiwan)"
identifier: taiwan-guomin-shenfenzheng-tongyi-bianhao
version: 0.1.0
status: accepted
---

# Algorithm: National Identification Card Number (Taiwan)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust) (validator `taiwan-guomin-shenfenzheng-tongyi-bianhao`), and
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

Summary of the rules: A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)`: `s` must be non-empty and contain only ASCII digits and
   upper-case letters, else report `Characters`. Lower-case letters are `Characters`.
2. **Length.** `len(s)` must be 10, else report `Length`. After step 1 `s` is all ASCII.
3. **Layout.** `s[0]` must be an upper-case letter, `s[1]` must be `1`, `2`, `8` or `9`, and
   `is_digits(s[1..])` (positions 1 to 9 all digits) must hold; otherwise report `Structure`.
4. **Check.** Let `code` be the index of `s[0]` in `ABCDEFGHJKLMNPQRSTUVXYWZIO` plus 10 (table
   below) and `d = digits_of(s[1..])` (nine digits). The sum
   `code div 10 + (code mod 10) * 9 + weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]` must be
   a multiple of 10, else report `Checksum`. (`weighted_sum` covers `d[0]` to `d[7]`; the check
   digit `d[8]` has weight 1.)
5. Accept.

### Letter codes

| Letter | A | B | C | D | E | F | G | H | J | K | L | M | N |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Code | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 |

| Letter | P | Q | R | S | T | U | V | X | Y | W | Z | I | O |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Code | 23 | 24 | 25 | 26 | 27 | 28 | 29 | 30 | 31 | 32 | 33 | 34 | 35 |

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                      # Characters
    if len(s) != 10:
        report Length                          # Length
    if not ('A' <= s[0] <= 'Z') or s[1] not in {'1', '2', '8', '9'} or not is_digits(s[1..]):
        report Structure                       # Structure
    code = (index of s[0] in "ABCDEFGHJKLMNPQRSTUVXYWZIO") + 10
    d = digits_of(s[1..])
    sum = code div 10 + (code mod 10) * 9 + weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]
    if sum mod 10 != 0:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character fails `is_upper_alnum`, so it is always reported as
  `Characters`, whatever the length.
- All 26 letters appear in the code order, so every first letter has a code.
- Worked example: `A123456789`: code 10 gives 1 + 0·9 = 1; 1·8 + 2·7 + 3·6 + 4·5 + 5·4 + 6·3 +
  7·2 + 8·1 = 130; plus the check digit 9: 1 + 130 + 9 = 140, a multiple of 10, so it is
  accepted.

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

### is_upper_alnum

`is_upper_alnum(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit or an ASCII upper-case letter.

```text
function is_upper_alnum(s):
    return len(s) > 0 and every character of s is in '0'..'9' or 'A'..'Z'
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

The reference implementation is section `taiwan-guomin-shenfenzheng-tongyi-bianhao` of `generator/defs/taiwan-guomin-shenfenzheng-tongyi-bianhao/defs/rust.rs` in the Rust
generator, emitted as the crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust).
