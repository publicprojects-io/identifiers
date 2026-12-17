---
title: "Algorithm: Civil Registration Number (Mongolia)"
identifier: mongol-registriin-dugaar
version: 0.1.0
status: accepted
---

# Algorithm: Civil Registration Number (Mongolia)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust) (validator `mongol-registriin-dugaar`), and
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

Summary of the rules: Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Date`: the embedded date of birth is not a real calendar date.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

`LETTERS` is the Mongolian Cyrillic upper-case alphabet, 35 letters (the 33 Russian letters plus
`Ө` and `Ү`): `АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ`. `letter(c)` is true when the character
`c` is one of them. Unlike every other identifier of the family, this one is **not** ASCII-only,
and its length is counted in **characters** (Unicode scalar values, that is code points), not in
UTF-8 bytes. Let `chars` be the sequence of characters of `s` and `count` its number of
characters.

1. **Characters.** `chars` must be non-empty and every character must be an ASCII digit `0` to
   `9` or satisfy `letter(c)`, else report `Characters`.
2. **Length.** `count` must be 10, else report `Length`. This is the number of characters, not
   `len(s)`: a valid value is 12 UTF-8 bytes long (each letter is 2 bytes).
3. **Layout.** `chars[0]` and `chars[1]` must satisfy `letter`, and `chars[2..10]` must all be
   ASCII digits, else report `Structure`.
4. **Birth date.** Let `d` be the eight digits `chars[2..10]` as an ASCII string (so byte and
   character positions in `d` coincide). `m = field(d[2..4])`. If `m > 20`, the year is
   `2000 + field(d[0..2])` and the month `m - 20`; otherwise the year is
   `1900 + field(d[0..2])` and the month `m`. `is_calendar_date(year, month, field(d[4..6]))`
   must hold, else report `Date`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ"
    letter(c) = c is one of the characters of LETTERS
    chars = the characters (code points) of s, in order
    if chars is empty or some c in chars is neither an ASCII digit nor letter(c):
        report Characters                                      # Characters
    if number of characters in chars != 10:
        report Length                                          # Length
    if not (letter(chars[0]) and letter(chars[1]) and every c in chars[2..10] is an ASCII digit):
        report Structure                                       # Structure
    d = chars[2..10] joined into a string
    m = field(d[2..4])
    if m > 20:
        year = 2000 + field(d[0..2]); month = m - 20
    else:
        year = 1900 + field(d[0..2]); month = m
    if not is_calendar_date(year, month, field(d[4..6])):
        report Date                                            # Date
    accept
```

## Notes

### Letter table

| Letter | Code point | Letter | Code point | Letter | Code point |
| --- | --- | --- | --- | --- | --- |
| А | U+0410 | Й | U+0419 | Ү | U+04AE |
| Б | U+0411 | К | U+041A | Ф | U+0424 |
| В | U+0412 | Л | U+041B | Х | U+0425 |
| Г | U+0413 | М | U+041C | Ц | U+0426 |
| Д | U+0414 | Н | U+041D | Ч | U+0427 |
| Е | U+0415 | О | U+041E | Ш | U+0428 |
| Ё | U+0401 | Ө | U+04E8 | Щ | U+0429 |
| Ж | U+0416 | П | U+041F | Ъ | U+042A |
| З | U+0417 | Р | U+0420 | Ы | U+042B |
| И | U+0418 | С | U+0421 | Ь | U+042C |
|  |  | Т | U+0422 | Э | U+042D |
|  |  | У | U+0423 | Ю | U+042E |
|  |  |  |  | Я | U+042F |

That is U+0410 to U+042F (32 letters) plus U+0401 `Ё`, U+04E8 `Ө` and U+04AE `Ү`. Membership
is an exact code-point comparison: no case folding and no Unicode normalization. Lower-case
Cyrillic (`уб90010112`), Latin look-alikes (`UB90010112`, ASCII `B`, `O`, ...), other Cyrillic
letters (such as Ukrainian `І` U+0406) and decomposed forms (`Е` followed by U+0308 COMBINING
DIAERESIS instead of `Ё`) all fail step 1 and are `Characters`.

### Counting

- Step 1 runs over every character before any length is measured, so any character outside
  the 45 allowed ones (ASCII digits and `LETTERS`) is `Characters` whatever the length.
- Step 2 counts characters: `УБ9001011` (9 characters, 11 bytes) is `Length`, and a 10-digit
  ASCII string such as `1234567890` (10 characters) passes step 2 and is `Structure`. An
  implementation that counts UTF-8 bytes, or UTF-16 code units, gets these wrong; every
  allowed character is in the Basic Multilingual Plane, but a counting method must still be
  per code point because the count happens only after step 1 has rejected everything else.
- After step 3 the eight trailing characters are ASCII digits, so `field` over `d` works on
  bytes as usual.

### Dates

- A month field of 21 to 32 marks a birth in 2000 or later (month 1 to 12); 1 to 12 is the
  1900s. A month field of 0, 13 to 20 or above 32 gives an impossible month and is `Date`.
- The sex digit (`chars[8]`) and the control digit (`chars[9]`) are not checked.
- Examples: `УБ90010112` (1990-01-01) and `ӨҮ02270934` (2002-07-09) are valid; `У190010112` is
  `Structure`; `УБ90130112` is `Date`.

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

The reference implementation is section `mongol-registriin-dugaar` of `generator/defs/mongol-registriin-dugaar/defs/rust.rs` in the Rust
generator, emitted as the crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust).
