---
title: "Algorithm: Identity Card Number (Costa Rica)"
identifier: costa-rica-cedula-de-identidad
version: 0.1.0
status: accepted
---

# Algorithm: Identity Card Number (Costa Rica)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`costa-rica-cedula-de-identidad`](https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/rust) (validator `costa-rica-cedula-de-identidad`), and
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

Summary of the rules: A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

## Steps

The input `s` is the compact form of the value as produced by the custom normalization below
(see also [Normalization](format.md#normalization)).

There is no check digit, so no checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 9 or 10, else report `Length`. This is
   `check_digits(s, [9, 10])`.
2. **Leading zero.** If `len(s)` is 10, `s` must start with `0`, else report `Structure`; drop
   that `0`, leaving nine digits.
3. **Province.** The (remaining) nine digits must not start with `0` (province 0 does not
   exist), else report `Structure`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9, 10])                                   # Characters, Length
    if len(s) == 10:
        if s[0] != "0":
            report Structure                                   # Structure
        s = s[1..]
    if s[0] == "0":
        report Structure                                       # Structure
    accept
```

## Custom normalization

`compact(value)` replaces the default rule. It reads the dashed written form P-TTTT-AAAA part
by part, zero-padding the volume (tomo) and entry (asiento), and otherwise falls back to the
default rule.

1. Let `t` be `value` with leading and trailing white space removed, as Rust `str::trim` does:
   every character with the Unicode `White_Space` property (space, tab, line feed, carriage
   return, no-break space U+00A0, ideographic space U+3000, and the others) is removed from
   both ends; nothing inside is touched.
2. Split `t` on every `-` into parts (empty parts are kept: `"1--2"` gives three parts, one
   empty).
3. If there are exactly 3 parts, each part satisfies `is_digits` (non-empty, ASCII digits
   only), the first part is exactly 1 character long, and the second and third are at most 4
   characters long each: return the first part, then the second left-padded with `0` to 4
   digits, then the third left-padded with `0` to 4 digits (always 9 digits).
4. Otherwise return `strip_separators(value)`: the original, untrimmed value with every space,
   dot, dash and slash removed.

```text
function compact(value):
    t = trim_unicode_white_space(value)
    parts = split(t, "-")
    if len(parts) == 3
       and is_digits(parts[0]) and is_digits(parts[1]) and is_digits(parts[2])
       and len(parts[0]) == 1 and len(parts[1]) <= 4 and len(parts[2]) <= 4:
        return parts[0] + left_pad(parts[1], 4, "0") + left_pad(parts[2], 4, "0")
    return strip_separators(value)
```

`left_pad(p, 4, "0")` prepends `0` characters until `p` is 4 characters long (a 4-digit part
is unchanged).

## Notes

- `1-613-584` becomes `106130584` and is valid; `0106130584` is valid (leading zero dropped);
  `0006130584` is `Structure` (province 0 after dropping the zero), as is `0-613-584`.
- The fallback works on the untrimmed value, so white space other than a plain space (a tab,
  a no-break space) at either end of an undashed value survives normalization and is
  `Characters`. A dashed value with such white space at the ends is trimmed and accepted.
- Spaces inside the dashed form (`1 - 613 - 584`) make the parts non-digit, so the fallback
  strips everything to `1613584`, which is `Length`.
- A dashed value whose parts are too long (for example `1-12345-1`) falls back and is judged
  on its stripped digits (`1123451`, `Length`).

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

The reference implementation is section `costa-rica-cedula-de-identidad` of `generator/defs/costa-rica-cedula-de-identidad/defs/rust.rs` in the Rust
generator, emitted as the crate [`costa-rica-cedula-de-identidad`](https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/rust).
