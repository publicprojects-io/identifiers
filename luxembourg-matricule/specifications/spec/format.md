---
title: "Format: National Identification Number (Matricule) (Luxembourg)"
identifier: luxembourg-matricule
version: 0.1.0
status: accepted
---

# Format: National Identification Number (Matricule) (Luxembourg)

## Written format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Rules in brief

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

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
| [CV-1](test-vectors.md#cv-1) | `1893 1201 05732` | `1893120105732` |

## Example

`1893 1201 05732` is valid; its compact form is `1893120105732`.
