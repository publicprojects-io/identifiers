---
title: "Format: Individual Health Card (TSI) (Spain)"
identifier: espana-tarjeta-sanitaria-individual
version: 0.1.0
status: accepted
---

# Format: Individual Health Card (TSI) (Spain)

## Written format

8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

## Rules in brief

Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.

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
| [CV-1](test-vectors.md#cv-1) | `BBBB12345678` | `BBBB12345678` |

## Example

`BBBB12345678` is valid; its compact form is `BBBB12345678`.
