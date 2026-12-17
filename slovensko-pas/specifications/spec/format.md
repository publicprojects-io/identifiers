---
title: "Format: National Passport Number (Slovakia)"
identifier: slovensko-pas
version: 0.1.0
status: accepted
---

# Format: National Passport Number (Slovakia)

## Written format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Rules in brief

Two upper-case letters followed by seven digits. No check digit is published.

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
| [CV-1](test-vectors.md#cv-1) | `AB1234567` | `AB1234567` |

## Example

`AB1234567` is valid; its compact form is `AB1234567`.
