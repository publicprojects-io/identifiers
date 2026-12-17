---
title: "Format: Individual Health Identifier (IHI) (Eire)"
identifier: eire-individual-health-identifier
version: 0.1.1
status: accepted
---

# Format: Individual Health Identifier (IHI) (Eire)

## Written format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Rules in brief

Ten digits. The Health Service Executive does not publish a check algorithm.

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
| [CV-1](test-vectors.md#cv-1) | `1234567890` | `1234567890` |

## Example

`1234567890` is valid; its compact form is `1234567890`.
