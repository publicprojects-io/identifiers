---
title: "Format: Personal Code (Latvia)"
identifier: latvija-personas-kods
version: 0.1.1
status: accepted
---

# Format: Personal Code (Latvia)

## Written format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Rules in brief

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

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
| [CV-1](test-vectors.md#cv-1) | `161175-19997` | `16117519997` |
| [CV-2](test-vectors.md#cv-2) | `161175-19998` | `16117519998` |
| [CV-3](test-vectors.md#cv-3) | `311175-19997` | `31117519997` |
| [CV-4](test-vectors.md#cv-4) | `161175-39997` | `16117539997` |
| [CV-5](test-vectors.md#cv-5) | `161175-1999` | `1611751999` |
| [CV-6](test-vectors.md#cv-6) | `161175-1999x` | `1611751999x` |
| [CV-7](test-vectors.md#cv-7) | `290200-20017` | `29020020017` |
| [CV-8](test-vectors.md#cv-8) | `290200-00017` | `29020000017` |

## Example

`161175-19997` is valid; its compact form is `16117519997`.
