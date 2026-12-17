---
title: "Algorithm: Personal Identity Number (Sweden)"
identifier: sverige-personnummer
version: 0.1.0
status: accepted
---

# Algorithm: Personal Identity Number (Sweden)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust) (validator `sverige-personnummer`), and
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

Summary of the rules: Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Date`: the embedded date of birth is not a real calendar date.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value as produced by the custom normalization below
(see also [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10 or 12, else report `Length`. This is
   `check_digits(s, [10, 12])`.
2. **Ten-digit form.** `ten = s[2..]` when `len(s)` is 12 (drop the two century digits),
   otherwise `ten = s`.
3. **Month and day.** `mm = field(ten[2..4])`, `dd = field(ten[4..6])`. If `dd > 60`
   (samordningsnummer), subtract 60 from `dd`.
4. **Date.** For a 12-digit `s`, `is_calendar_date(field(s[0..4]), mm, dd)` must hold. For a
   10-digit `s`, `mm` must be 1 to 12 and `dd` 1 to 31 (no calendar, no leap-year check).
   Otherwise report `Date`.
5. **Luhn.** `luhn_valid(ten)` must hold (the Luhn check over the ten-digit form only; the
   century digits of the long form are not part of it), else report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10, 12])                                  # Characters, Length
    ten = s[2..] if len(s) == 12 else s
    mm = field(ten[2..4])
    dd = field(ten[4..6])
    if dd > 60:
        dd = dd - 60
    if len(s) == 12:
        date_ok = is_calendar_date(field(s[0..4]), mm, dd)
    else:
        date_ok = (1 <= mm <= 12) and (1 <= dd <= 31)
    if not date_ok:
        report Date                                            # Date
    if not luhn_valid(ten):
        report Checksum                                        # Checksum
    accept
```

## Custom normalization

`compact(value)` replaces the default rule: first `strip_separators(value)` (remove every
space, dot, dash and slash), then remove every `+` as well. The `+` that replaces `-` for people
aged 100 or more carries no information the digits need. Nothing else is changed (no
re-casing, no other characters removed).

```text
function compact(value):
    return strip_separators(value) with every "+" removed
```

## Notes

- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
- Day 60 stays 60 and is `Date`; days 61 to 91 become 1 to 31; days 92 to 99 become 32 to 39
  and are `Date`.
- In the ten-digit form an impossible day of a real month (for example 31 February, `0231`)
  passes the date step, since only the ranges are checked.
- The twelve-digit form checks the full date with its four-digit year, leap years included,
  but its first two digits are otherwise unchecked and outside the Luhn sum.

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

### luhn_valid

`luhn_valid(digits) -> boolean`

True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1). False when
`digits` is not all ASCII digits or is empty.

```text
function luhn_valid(digits):
    if not is_digits(digits):
        return false
    sum = 0
    for i, c in enumerate(reverse(digits)):       # i = 0 for the last (check) digit
        d = code(c) - code('0')
        if i is odd:
            d = d * 2
            if d > 9: d = d - 9
        sum = sum + d
    return sum mod 10 == 0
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

The reference implementation is section `sverige-personnummer` of `generator/defs/sverige-personnummer/defs/rust.rs` in the Rust
generator, emitted as the crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust).
