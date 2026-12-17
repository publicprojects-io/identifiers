---
title: "Algorithm: Hong Kong Identity Card Number (Hong Kong)"
identifier: hong-kong-identity-card
version: 0.1.0
status: accepted
---

# Algorithm: Hong Kong Identity Card Number (Hong Kong)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust) (validator `hong-kong-identity-card`), and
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

Normalization: This identifier has its own normalization, defined in [Custom normalization](#custom-normalization) below.

Summary of the rules: One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
3. `Length`: too few or too many characters once separators are removed.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).
For this number that is the value with separators and every bracket removed (see Custom
normalization below).

1. **Characters.** `is_upper_alnum(s)`: `s` must be non-empty and contain only ASCII digits and
   upper-case letters, else report `Characters`. Lower-case letters are `Characters`.
2. **Layout and length.** Let `letters` be the number of upper-case letters at the start of `s`
   (the run stops at the first digit; it may be 0 or more than 2). The layout is right when all
   of these hold, checked in this order and stopping at the first that fails:
   - `letters` is 1 or 2;
   - `len(s) == letters + 7`;
   - `is_digits(s[letters..letters + 6])` (six digits after the letters);
   - the last character `s[len(s) - 1]` is an ASCII digit or `A`.

   If the layout is wrong: when `len(s)` is 8 or 9, report `Structure`; at any other length,
   report `Length`. After step 1 `s` is all ASCII, so length is in characters.
3. **Check character.** Letter values are `A` = 10 to `Z` = 35 (code - code of `A` + 10). Build
   eight values: first slot 36 when `letters` is 1, else the value of `s[0]`; second slot the
   value of `s[letters - 1]` (the last leading letter); then `digits_of(s[letters..letters + 6])`.
   Let `sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])` and `n = 11 - sum mod 11` (1 to 11).
   The expected character is `0` when `n` is 11, `A` when `n` is 10, and the digit `n` otherwise.
   It must equal the last character of `s`, else report `Checksum`.
4. Accept.

## Pseudocode

```text
function letter(c):
    return (c - 'A') + 10

function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                      # Characters
    letters = number of leading characters of s in 'A'..'Z'
    last = s[len(s) - 1]
    shape = (letters == 1 or letters == 2)
            and len(s) == letters + 7
            and is_digits(s[letters..letters + 6])
            and (last is an ASCII digit or last == 'A')
    if not shape:
        if len(s) == 8 or len(s) == 9:
            report Structure                   # Structure
        report Length                          # Length
    first = 36 if letters == 1 else letter(s[0])
    values = [first, letter(s[letters - 1])] + digits_of(s[letters..letters + 6])
    sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
    n = 11 - (sum mod 11)
    if n == 11: expected = '0'
    else if n == 10: expected = 'A'
    else: expected = the digit character for n
    if expected != last:
        report Checksum                        # Checksum
    accept
```

## Custom normalization

`compact(value)` first applies `strip_separators(value)` (removes every space, `.`, `-` and `/`),
then removes every `(` and `)` wherever they occur. Nothing else is changed (no case folding),
so `A123456(3)` becomes `A1234563`.

```text
function compact(value):
    t = strip_separators(value)
    return t with every '(' and ')' removed
```

## Notes

- Non-ASCII input: a non-ASCII character fails `is_upper_alnum`, so it is always reported as
  `Characters`, whatever the length.
- `Structure` versus `Length` depends only on the total length: any wrong layout at 8 or 9
  characters is `Structure` (for example `12345678` with no leading letter, `ABC123456` with
  three, `A12345B7` with a letter among the digits, or `A123456B` with a check letter other than
  `A`), and at any other length it is `Length`, even if the letter count is the cause (for
  example `ABC1234567`, 10 characters).
- A check character `A` cannot be confused with a leading letter: the leading-letter run stops at
  the first digit.
- Worked example: `A123456(3)` compacts to `A1234563`: values 36 10 1 2 3 4 5 6 weighted 9 down
  to 2 give 324 + 80 + 7 + 12 + 15 + 16 + 15 + 12 = 481; 481 mod 11 = 8; 11 - 8 = 3, matching
  the last character.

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

The reference implementation is section `hong-kong-identity-card` of `generator/defs/hong-kong-identity-card/defs/rust.rs` in the Rust
generator, emitted as the crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust).
