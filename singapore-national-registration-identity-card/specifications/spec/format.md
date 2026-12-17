---
title: "Format: National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore)"
identifier: singapore-national-registration-identity-card
version: 0.1.1
status: accepted
---

# Format: National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore)

## Written format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Rules in brief

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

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
| [CV-1](test-vectors.md#cv-1) | `S1234567D` | `S1234567D` |

## Example

`S1234567D` is valid; its compact form is `S1234567D`.
