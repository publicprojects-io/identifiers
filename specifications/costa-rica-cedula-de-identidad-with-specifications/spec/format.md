---
title: "Format: Identity Card Number (Costa Rica)"
identifier: costa-rica-cedula-de-identidad
version: 0.1.0
status: accepted
---

# Format: Identity Card Number (Costa Rica)

## Written format

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Rules in brief

A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier as the validator reads it: separators removed (keeps nothing but digits; the written form P-TTTT-AAAA is checked part by part); nothing else is touched.

This identifier has its own normalization; it is defined step by step in [algorithm.md](algorithm.md#custom-normalization).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `1-0613-0584` | `106130584` |
| [CV-2](test-vectors.md#cv-2) | `1-613-584` | `106130584` |

## Example

`1-0613-0584` is valid; its compact form is `106130584`.
