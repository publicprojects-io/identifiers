---
title: "Format: Citizen Service Number (BSN) (Netherlands)"
identifier: nederland-burgerservice-nummer
version: 0.1.0
status: accepted
---

# Format: Citizen Service Number (BSN) (Netherlands)

## Written format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Rules in brief

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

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
| [CV-1](test-vectors.md#cv-1) | `111222333` | `111222333` |

## Example

`111222333` is valid; its compact form is `111222333`.
