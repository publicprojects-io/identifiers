---
title: "Algorithm: French Social Security Number (NIR) (France)"
identifier: france-numero-d-identification-au-repertoire
version: 0.1.0
status: accepted
---

# Algorithm: French Social Security Number (NIR) (France)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust) (validator `france-numero-d-identification-au-repertoire`), and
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

Summary of the rules: Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `s` must be non-empty and every character must be an ASCII digit or the
   upper-case letter `A` or `B`, else report `Characters` (lower case `a`/`b`, any other letter
   and any non-ASCII character are `Characters`).
2. **Length.** `len(s)` must be 15, else report `Length`. After step 1 `s` is ASCII, so this
   counts characters.
3. **Structure.** `s[0..5]` must be all digits; the department `s[5..7]` must be two digits or
   exactly `2A` or `2B`; `s[7..15]` must be all digits (`is_digits`). Otherwise (a letter
   anywhere but position 6, or `A`/`B` after a digit other than `2`) report `Structure`.
4. **Key.** Take the body `s[0..13]` and replace every `2A` with `19`, then every `2B` with `18`
   (left-to-right, non-overlapping; after step 3 only the department can match). The key
   `number(s[13..15])` must equal `97 - modulo(body, 97)`, else report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    if s == "" or some character of s is not in "0123456789AB":
        report Characters                                      # Characters
    if len(s) != 15:
        report Length                                          # Length
    department = s[5..7]
    if not is_digits(s[..5])
       or not (is_digits(department) or department == "2A" or department == "2B")
       or not is_digits(s[7..]):
        report Structure                                       # Structure
    body = replace_all(replace_all(s[..13], "2A", "19"), "2B", "18")
    if 97 - modulo(body, 97) != number(s[13..]):
        report Checksum                                        # Checksum
    accept
```

## Notes

- Layout: `s[0]` sex, `s[1..3]` birth year, `s[3..5]` birth month, `s[5..7]` department,
  `s[7..10]` commune, `s[10..13]` order number, `s[13..15]` key. None of the date fields is
  checked; there is no `Date` rule.
- The key is always 1 to 97, so a key of `00` or `98`/`99` is always `Checksum`.
- Corsica: 2A is read as 19 and 2B as 18 for the key only.
  `replace_all(t, a, b)` replaces every non-overlapping occurrence of `a` in `t`, scanning left
  to right, with `b`.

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

### modulo

`modulo(digits, n) -> integer`

An all-digit string taken as a decimal number, modulo `n`, computed digit by digit so that a
long number needs no big integers.

```text
function modulo(digits, n):
    r = 0
    for each byte b of utf8(digits):
        r = (r * 10 + (b - 48) mod 256) mod n
    return r
```

## Source

The reference implementation is section `france-numero-d-identification-au-repertoire` of `generator/defs/france-numero-d-identification-au-repertoire/defs/rust.rs` in the Rust
generator, emitted as the crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust).
