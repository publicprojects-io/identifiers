---
title: "Algorithm: Tax Identification Number (Spain)"
identifier: espana-codigo-de-identificacion-fiscal
version: 0.1.0
status: accepted
---

# Algorithm: Tax Identification Number (Spain)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust) (validator `espana-codigo-de-identificacion-fiscal`), and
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

Summary of the rules: Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 9, else report `Length` (`s` is ASCII after step 1).
3. **Structure.** `s[0..8]` must be digits (`is_digits`) and `s[8]` an upper-case letter, else
   report `Structure`.
4. **Control letter.** The character at index `number(s[0..8]) mod 23` of
   `TRWAGMYFPDXBNJZSQVHLCKE` must equal `s[8]`, else report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 9:
        report Length                                          # Length
    if not is_digits(s[..8]) or s[8] not in "A".."Z":
        report Structure                                       # Structure
    table = "TRWAGMYFPDXBNJZSQVHLCKE"
    if table[number(s[..8]) mod 23] != s[8]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Control letters by remainder: 0 `T`, 1 `R`, 2 `W`, 3 `A`, 4 `G`, 5 `M`, 6 `Y`, 7 `F`, 8 `P`,
  9 `D`, 10 `X`, 11 `B`, 12 `N`, 13 `J`, 14 `Z`, 15 `S`, 16 `Q`, 17 `V`, 18 `H`, 19 `L`, 20 `C`,
  21 `K`, 22 `E`.
- A NIE (leading `X`, `Y` or `Z`) or a CIF is `Structure`; lower-case letters and non-ASCII
  characters (including `Ñ`) are `Characters`.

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

## Source

The reference implementation is section `espana-codigo-de-identificacion-fiscal` of `generator/defs/espana-codigo-de-identificacion-fiscal/defs/rust.rs` in the Rust
generator, emitted as the crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust).
