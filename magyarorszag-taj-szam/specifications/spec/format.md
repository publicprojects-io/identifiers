---
title: "Format: Social Security Identification Sign (TAJ) (Hungary)"
identifier: magyarorszag-taj-szam
version: 0.1.1
status: accepted
---

# Format: Social Security Identification Sign (TAJ) (Hungary)

## Written format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Rules in brief

Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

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
| [CV-1](test-vectors.md#cv-1) | `111 111 110` | `111111110` |
| [CV-2](test-vectors.md#cv-2) | `123 456 788` | `123456788` |
| [CV-3](test-vectors.md#cv-3) | `123 456 789` | `123456789` |
| [CV-4](test-vectors.md#cv-4) | `123 456 78` | `12345678` |
| [CV-5](test-vectors.md#cv-5) | `123 456 78x` | `12345678x` |
| [CV-6](test-vectors.md#cv-6) | `111 111 111` | `111111111` |

## Example

`111 111 110` is valid; its compact form is `111111110`.
