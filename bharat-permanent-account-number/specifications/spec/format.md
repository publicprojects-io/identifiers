---
title: "Format: Permanent Account Number (PAN) (India)"
identifier: bharat-permanent-account-number
version: 0.1.1
status: accepted
---

# Format: Permanent Account Number (PAN) (India)

## Written format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Rules in brief

Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.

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
| [CV-1](test-vectors.md#cv-1) | `ABCPE1234F` | `ABCPE1234F` |

## Example

`ABCPE1234F` is valid; its compact form is `ABCPE1234F`.
