---
title: "Format: Aadhaar (India)"
identifier: bharat-aadhaar
version: 0.1.1
status: accepted
---

# Format: Aadhaar (India)

## Written format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Rules in brief

Twelve digits, the first 2 to 9, the last a Verhoeff check digit.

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
| [CV-1](test-vectors.md#cv-1) | `2341 2341 2346` | `234123412346` |
| [CV-2](test-vectors.md#cv-2) | `1341 2341 2346` | `134123412346` |
| [CV-3](test-vectors.md#cv-3) | `2341 2341 2345` | `234123412345` |

## Example

`2341 2341 2346` is valid; its compact form is `234123412346`.
