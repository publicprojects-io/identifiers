---
title: "Algorithm: National Register Number (NRN) (Belgium)"
identifier: belgique-numero-de-registre-national
version: 0.1.0
status: accepted
---

# Algorithm: National Register Number (NRN) (Belgium)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust) (validator `belgique-numero-de-registre-national`), and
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

Summary of the rules: Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Date`: the embedded date of birth is not a real calendar date.
4. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
5. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. **Month.** `month = field(s[2..4])`. It must be 0 to 12, 20 to 32 or 40 to 52, else
   report `Date`.
3. **Day.** `day = field(s[4..6])`. It must be at most 31, else report `Date`. The month/day
   pair is not checked against a calendar (00 is allowed for an unknown month or day).
4. **Serial.** `field(s[6..9])` must not be 0 (serial `000` is never issued), else report
   `Structure`.
5. **Check.** `check = number(s[9..11])`, `base = number(s[0..9])`. With
   `expected(n) = 97 - (n mod 97)` (a value from 1 to 97), the number is valid if
   `check == expected(base)` (born before 2000) or `check == expected(2000000000 + base)` (born
   in 2000 or later, a `2` prefixed to the nine digits); if neither holds, report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    month = field(s[2..4])
    day = field(s[4..6])
    if month > 12 and not (20 <= month <= 32) and not (40 <= month <= 52):
        report Date                                            # Date
    if day > 31:
        report Date                                            # Date
    if field(s[6..9]) == 0:
        report Structure                                       # Structure
    check = number(s[9..])
    base = number(s[..9])
    expected(n) = 97 - (n mod 97)
    if check == expected(base) or check == expected(2000000000 + base):
        accept
    report Checksum                                            # Checksum
```

## Notes

- Layout: `s[0..2]` YY, `s[2..4]` MM, `s[4..6]` DD, `s[6..9]` serial (odd men, even women),
  `s[9..11]` check.
- Month 00 means an unknown month; 20 to 32 and 40 to 52 are bis numbers (20 or 40 added to
  the month). Months 13 to 19, 33 to 39 and 53 to 99 are `Date`. The year is never checked and
  the month and day are not combined, so 31 February passes the date rules.
- The check is never 00, so a check field of `00` is always `Checksum`.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.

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

The reference implementation is section `belgique-numero-de-registre-national` of `generator/defs/belgique-numero-de-registre-national/defs/rust.rs` in the Rust
generator, emitted as the crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust).
