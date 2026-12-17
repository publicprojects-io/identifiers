---
title: "Format: Individual Healthcare Identifier (IHI) (Australia)"
identifier: australia-individual-healthcare-identifier
version: 0.1.1
status: accepted
---

# Format: Individual Healthcare Identifier (IHI) (Australia)

## Written format

16 digits assigned by the Healthcare Identifiers Service.

## Rules in brief

Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.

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
| [CV-1](test-vectors.md#cv-1) | `8003 6087 6543 2109` | `8003608765432109` |

## Example

`8003 6087 6543 2109` is valid; its compact form is `8003608765432109`.
