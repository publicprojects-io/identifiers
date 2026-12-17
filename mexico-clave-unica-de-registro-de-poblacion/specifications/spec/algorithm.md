---
title: "Algorithm: Unique Population Registry Code (CURP) (Mexico)"
identifier: mexico-clave-unica-de-registro-de-poblacion
version: 0.1.0
status: accepted
---

# Algorithm: Unique Population Registry Code (CURP) (Mexico)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust) (validator `mexico-clave-unica-de-registro-de-poblacion`), and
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

Summary of the rules: Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Date`: the embedded date of birth is not a real calendar date.
5. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).
For a CURP that is the value exactly as given, with nothing removed (see Custom normalization
below).

1. **Characters.** `s` must be non-empty and every character must be an ASCII digit, an
   upper-case letter `A` to `Z`, or `Ñ` (U+00D1, the only non-ASCII character allowed); else
   report `Characters`. Lower case (including `ñ`), spaces, dashes and any other punctuation are
   `Characters`.
2. **Length.** The number of **characters** (Unicode scalar values, not bytes) must be 18, else
   report `Length`. `Ñ` counts as one character here even though it is two UTF-8 bytes.
3. **No Ñ.** If `s` contains any non-ASCII character (after step 1 that can only be `Ñ`), report
   `Structure`: RENAPO writes `X` in place of `Ñ`, so a real CURP is plain ASCII. From here `s`
   is all ASCII and positions are byte positions.
4. **Layout.** All of the following must hold, else report `Structure`:
   - `is_upper(s[0..4])`: positions 0 to 3 are upper-case letters (from the names);
   - `is_digits(s[4..10])`: positions 4 to 9 are digits (birth date YYMMDD);
   - `s[10]` is `H`, `M` or `X` (sex);
   - `is_upper(s[11..16])`: positions 11 to 15 are upper-case letters (state of birth and
     internal consonants);
   - `is_upper_alnum(s[16..17])`: position 16 is a digit or upper-case letter (the
     disambiguator);
   - `s[17]` is an ASCII digit (the check digit).
5. **Date.** `is_month_day(field(s[6..8]), field(s[8..10]))` must hold (month at positions 6-7,
   day at 8-9; the year at 4-5 is not used, so 29 February is accepted for any year), else
   report `Date`.
6. **Check digit.** Give each of the first 17 characters its value in the alphabet
   `0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ` (see the table below) and weight position `i` (0 to 16)
   with `18 - i` (18 for the first character down to 2 for the seventeenth). The check
   `(10 - sum mod 10) mod 10` must equal the digit value of `s[17]`, else report `Checksum`.
7. Accept.

### Character values

| Characters | Values |
| --- | --- |
| `0` to `9` | 0 to 9 |
| `A` `B` `C` `D` `E` `F` `G` `H` `I` `J` `K` `L` `M` `N` | 10 11 12 13 14 15 16 17 18 19 20 21 22 23 |
| (`Ñ`, never reached) | 24 |
| `O` `P` `Q` `R` `S` `T` `U` `V` `W` `X` `Y` `Z` | 25 26 27 28 29 30 31 32 33 34 35 36 |

In code: a digit is its value; `A` to `N` is (code - code of `A`) + 10; `O` to `Z` is (code -
code of `A`) + 11.

## Pseudocode

```text
function value(c):
    if c is an ASCII digit: return c - '0'
    if 'A' <= c <= 'N': return (c - 'A') + 10
    return (c - 'A') + 11                      # 'O' to 'Z'

function validate_compact(s):
    if len(s) == 0:
        report Characters                      # Characters
    for each character c in s:
        if not (c is an ASCII digit or 'A' <= c <= 'Z' or c == 'Ñ'):
            report Characters                  # Characters
    if number of characters in s != 18:
        report Length                          # Length
    if s contains a non-ASCII character:
        report Structure                       # Structure
    if not (is_upper(s[0..4]) and is_digits(s[4..10])
            and s[10] in {'H', 'M', 'X'}
            and is_upper(s[11..16]) and is_upper_alnum(s[16..17])
            and s[17] is an ASCII digit):
        report Structure                       # Structure
    if not is_month_day(field(s[6..8]), field(s[8..10])):
        report Date                            # Date
    sum = 0
    for i from 0 to 16:
        sum = sum + value(s[i]) * (18 - i)
    if (10 - (sum mod 10)) mod 10 != s[17] - '0':
        report Checksum                        # Checksum
    accept
```

## Custom normalization

`compact(value)` returns `value` unchanged: no separators, spaces or brackets are removed and no
case is changed. This replaces the default rule, so `GODE-561231...` or a CURP with a space is
reported as `Characters`, and lower-case input is `Characters`.

```text
function compact(value):
    return value
```

## Notes

- Non-ASCII input: any non-ASCII character other than `Ñ` is `Characters` (step 1 runs first).
  An 18-character string containing `Ñ` is `Structure`; with `Ñ` and a character count other
  than 18 it is `Length`. Because length counts characters, `Ñ` adds 1, not 2.
- The year digits (positions 4-5) and the disambiguator are not used for the date, so century is
  unknown and `is_month_day` (which allows 29 February) is used.
- Worked example: `GODE561231HDFRRN00`: month 12, day 31; values G=16 O=25 D=13 E=14 5 6 1 2 3 1
  H=17 D=13 F=15 R=28 R=28 N=23 0 weighted 18 down to 2 sum to 1990; (10 - 0) mod 10 = 0, which
  equals the last digit, so it is accepted.

## Helpers

The shared helpers this algorithm uses, with the same names and meaning as in the reference
implementation.

### is_digits

`is_digits(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit `0`-`9`.

```text
function is_digits(s):
    return len(s) > 0 and every character of s is in '0'..'9'
```

### is_upper

`is_upper(s) -> boolean`

True when `s` is non-empty and every character is an ASCII upper-case letter `A`-`Z`.

```text
function is_upper(s):
    return len(s) > 0 and every character of s is in 'A'..'Z'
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

### is_month_day

`is_month_day(month, day) -> boolean`

True when the month and day could be a real day in some year: February allows 29, because the
century of a two-digit year is not always known.

```text
function is_month_day(month, day):
    return is_calendar_date(2000, month, day)
```

## Source

The reference implementation is section `mexico-clave-unica-de-registro-de-poblacion` of `generator/defs/mexico-clave-unica-de-registro-de-poblacion/defs/rust.rs` in the Rust
generator, emitted as the crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust).
