---
title: "Algorithm: Personal Numerical Code (CNP) (Romania)"
identifier: romania-cod-numeric-personal
version: 0.1.0
status: accepted
---

# Algorithm: Personal Numerical Code (CNP) (Romania)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust) (validator `romania-cod-numeric-personal`), and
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

Summary of the rules: Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Date`: the embedded date of birth is not a real calendar date.
5. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **First digit.** `d = digits_of(s)`. `d[0]` must not be 0, else report `Structure`.
3. **County.** `county = field(s[7..9])` must be 1 to 46, 51 or 52, else report `Structure`.
4. **Date.** `month = field(s[3..5])`, `day = field(s[5..7])`. Century from `d[0]`: 1 or 2 the
   1900s, 3 or 4 the 1800s, 5 or 6 the 2000s, 7 to 9 unknown. With a century,
   `is_calendar_date(century + field(s[1..3]), month, day)` must hold; without one,
   `is_month_day(month, day)` (29 February always allowed). Otherwise report `Date`.
5. **Check digit.** `remainder = weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) mod 11`
   over `d[0]` to `d[11]`; a remainder of 10 is written as 1. It must equal `d[12]`, else
   report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    d = digits_of(s)
    if d[0] == 0:
        report Structure                                       # Structure
    county = field(s[7..9])
    if not ((1 <= county <= 46) or county == 51 or county == 52):
        report Structure                                       # Structure
    month = field(s[3..5])
    day = field(s[5..7])
    if d[0] in [1, 2]: century = 1900
    else if d[0] in [3, 4]: century = 1800
    else if d[0] in [5, 6]: century = 2000
    else: century = none
    if century != none:
        date_ok = is_calendar_date(century + field(s[1..3]), month, day)
    else:
        date_ok = is_month_day(month, day)
    if not date_ok:
        report Date                                            # Date
    remainder = weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) mod 11
    check = 1 if remainder == 10 else remainder
    if check != d[12]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- The structure rules (first digit, county) run before the date: a bad county with a bad date
  is `Structure`.
- Layout: `d[0]` sex and century, `s[1..7]` YYMMDD, `s[7..9]` county, `s[9..12]` serial,
  `s[12]` check digit.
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

### digits_of

`digits_of(s) -> list of integers`

The value 0-9 of each character of an all-digit string, in order. Precisely, for each UTF-8
byte `b` of `s` the value is `(b - 48) mod 256`: meaningful for the digits `0`-`9`, and for an
ASCII letter its distance from `0` (`A` gives 17).

```text
function digits_of(s):
    return [(b - 48) mod 256 for each byte b of utf8(s)]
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

### is_month_day

`is_month_day(month, day) -> boolean`

True when the month and day could be a real day in some year: February allows 29, because the
century of a two-digit year is not always known.

```text
function is_month_day(month, day):
    return is_calendar_date(2000, month, day)
```

## Source

The reference implementation is section `romania-cod-numeric-personal` of `generator/defs/romania-cod-numeric-personal/defs/rust.rs` in the Rust
generator, emitted as the crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust).
