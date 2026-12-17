---
title: "Format: Birth Number / National Identification Number (Czech Republic)"
identifier: cesko-rodne-cislo
version: 0.1.1
status: accepted
---

# Format: Birth Number / National Identification Number (Czech Republic)

## Written format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Rules in brief

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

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
| [CV-1](test-vectors.md#cv-1) | `736028/5163` | `7360285163` |
| [CV-2](test-vectors.md#cv-2) | `710319/2745` | `7103192745` |
| [CV-3](test-vectors.md#cv-3) | `535319/123` | `535319123` |
| [CV-4](test-vectors.md#cv-4) | `710319/2746` | `7103192746` |
| [CV-5](test-vectors.md#cv-5) | `711319/2745` | `7113192745` |
| [CV-6](test-vectors.md#cv-6) | `710319/123` | `710319123` |
| [CV-7](test-vectors.md#cv-7) | `530101/123` | `530101123` |
| [CV-8](test-vectors.md#cv-8) | `540101/123` | `540101123` |
| [CV-9](test-vectors.md#cv-9) | `047101/0012` | `0471010012` |
| [CV-10](test-vectors.md#cv-10) | `800101/0040` | `8001010040` |
| [CV-11](test-vectors.md#cv-11) | `010229/0016` | `0102290016` |
| [CV-12](test-vectors.md#cv-12) | `736028/5164` | `7360285164` |

## Example

`736028/5163` is valid; its compact form is `7360285163`.
