---
title: "Algorithm: Birth Number / National Identification Number (Czech Republic)"
identifier: cesko-rodne-cislo
version: 0.1.0
status: accepted
---

# Algorithm: Birth Number / National Identification Number (Czech Republic)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`cesko-rodne-cislo`](https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/rust) (validator `cesko-rodne-cislo`), and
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

Summary of the rules: YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Date`: the embedded date of birth is not a real calendar date.
5. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 9 or 10, else report `Length`. This is
   `check_digits(s, [9, 10])`.
2. **Fields.** `yy = field(s[0..2])`, `month = field(s[2..4])`, `day = field(s[4..6])`.
3. **Old format.** If `len(s)` is 9 and `yy >= 54`, report `Structure` (nine-digit numbers
   were only issued before 1954).
4. **Month offsets.** If `month > 50` subtract 50 (women); then, if `month > 20`, subtract 20
   (the extra offset used since 2004).
5. **Date.** The year is `2000 + yy` when `len(s)` is 10 and `yy < 54`, otherwise `1900 + yy`.
   `is_calendar_date(year, month, day)` must hold, else report `Date`.
6. **Nine digits.** If `len(s)` is 9, accept (no check digit).
7. **Check digit.** Accept if `number(s)` is divisible by 11, or if `number(s[0..9]) mod 11` is
   10 and `number(s[9..10])` is 0; otherwise report `Checksum`.
8. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9, 10])                                   # Characters, Length
    yy = field(s[0..2])
    month = field(s[2..4])
    day = field(s[4..6])
    if len(s) == 9 and yy >= 54:
        report Structure                                       # Structure
    if month > 50: month = month - 50
    if month > 20: month = month - 20
    year = 2000 + yy if (len(s) == 10 and yy < 54) else 1900 + yy
    if not is_calendar_date(year, month, day):
        report Date                                            # Date
    if len(s) == 9:
        accept
    first9 = number(s[..9])
    check = number(s[9..])
    if number(s) mod 11 == 0 or (first9 mod 11 == 10 and check == 0):
        accept
    report Checksum                                            # Checksum
```

## Notes

- Month values after the offsets: 01-12 men, 51-62 women, 21-32 men and 71-82 women with the
  2004 extra offset. Others are `Date`: for example 50 becomes 30, 00 stays 0, 13-20 stay as
  they are. The offsets are removed whatever the year.
- The ten-digit value fits in an unsigned 64-bit integer, so `number` never saturates here.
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

### is_calendar_date

`is_calendar_date(year, month, day) -> boolean`

True when `year` (a full year, such as 1985), `month` (1 to 12) and `day` name a real day of
the proleptic Gregorian calendar: a year is a leap year when divisible by 4 and not by 100, or
divisible by 400. A month outside 1 to 12 is false; a day of 0 is false.

```text
function is_calendar_date(year, month, day):
    leap = (year mod 4 == 0 and year mod 100 != 0) or year mod 400 == 0
    if month in {1, 3, 5, 7, 8, 10, 12}: last = 31
    else if month in {4, 6, 9, 11}: last = 30
    else if month == 2: last = 29 if leap else 28
    else: return false
    return 1 <= day <= last
```

## Source

The reference implementation is section `cesko-rodne-cislo` of `generator/defs/cesko-rodne-cislo/defs/rust.rs` in the Rust
generator, emitted as the crate [`cesko-rodne-cislo`](https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/rust).
