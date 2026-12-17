---
title: "Algorithm: National Identity Document (DNI) (Peru)"
identifier: peru-documento-nacional-de-identidad
version: 0.1.0
status: accepted
---

# Algorithm: National Identity Document (DNI) (Peru)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust) (validator `peru-documento-nacional-de-identidad`), and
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

Summary of the rules: Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 8 or 9, else report `Length` (`s` is ASCII after step 1).
3. **Number.** `s[0..8]` must be all digits (`is_digits`), else report `Characters` (not
   `Structure`).
4. **No check character.** If `len(s)` is 8, accept.
5. **Check character.** `r = weighted_sum(digits_of(s[0..8]), [3, 2, 7, 6, 5, 4, 3, 2]) mod 11`.
   `s[8]` must equal the character at index `r` of `65432110987` or the character at index
   `r` of `KJIHGFEDCBA`, else report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 8 and len(s) != 9:
        report Length                                          # Length
    if not is_digits(s[..8]):
        report Characters                                      # Characters
    if len(s) == 8:
        accept
    r = weighted_sum(digits_of(s[..8]), [3, 2, 7, 6, 5, 4, 3, 2]) mod 11
    if s[8] != "65432110987"[r] and s[8] != "KJIHGFEDCBA"[r]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Check tables by `r`:

  | r | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
  |---|---|---|---|---|---|---|---|---|---|---|---|
  | digit | 6 | 5 | 4 | 3 | 2 | 1 | 1 | 0 | 9 | 8 | 7 |
  | letter | K | J | I | H | G | F | E | D | C | B | A |

- The digit and letter forms are equally accepted; the digit `1` is correct for both `r = 5`
  and `r = 6`.
- The length is checked before the number: an eight- or nine-character value with a letter in
  `s[0..8]` is `Characters`, a value of another length is `Length`.
- Examples: `10117410` and `10117410G` are valid (r = 4); `101174103` is `Checksum`.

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

The reference implementation is section `peru-documento-nacional-de-identidad` of `generator/defs/peru-documento-nacional-de-identidad/defs/rust.rs` in the Rust
generator, emitted as the crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust).
