---
title: "Format: Social Insurance Number (SVNR) (Austria)"
identifier: osterreich-sozialversicherungsnummer
version: 0.1.1
status: accepted
---

# Format: Social Insurance Number (SVNR) (Austria)

## Written format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Rules in brief

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

Precisely: every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` is removed, wherever it appears; every other character, including other whitespace, letters of any case and non-ASCII characters, is kept in order. See [`strip_separators`](algorithm.md#strip_separators).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `1237 010180` | `1237010180` |
| [CV-2](test-vectors.md#cv-2) | `1238 010180` | `1238010180` |
| [CV-3](test-vectors.md#cv-3) | `1237 320180` | `1237320180` |
| [CV-4](test-vectors.md#cv-4) | `1237 01018` | `123701018` |

## Example

`1237 010180` is valid; its compact form is `1237010180`.
