---
title: "Format: National Identity Card Number (Liechtenstein)"
identifier: liechtenstein-national-identity-card-number
version: 0.1.1
status: accepted
---

# Format: National Identity Card Number (Liechtenstein)

## Written format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Rules in brief

Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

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
| [CV-1](test-vectors.md#cv-1) | `ID022143586` | `ID022143586` |

## Example

`ID022143586` is valid; its compact form is `ID022143586`.
