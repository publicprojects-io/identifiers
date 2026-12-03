---
title: "Format: Hong Kong Identity Card Number (Hong Kong)"
identifier: hong-kong-identity-card
version: 0.1.0
status: accepted
---

# Format: Hong Kong Identity Card Number (Hong Kong)

## Written format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Rules in brief

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier as the validator reads it: separators removed (also removes the brackets around the check digit); nothing else is touched.

This identifier has its own normalization; it is defined step by step in [algorithm.md](algorithm.md#custom-normalization).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `A123456(3)` | `A1234563` |
| [CV-2](test-vectors.md#cv-2) | `A123456(4)` | `A1234564` |
| [CV-3](test-vectors.md#cv-3) | `123456AB(3)` | `123456AB3` |
| [CV-4](test-vectors.md#cv-4) | `A12345(3)` | `A123453` |
| [CV-5](test-vectors.md#cv-5) | `a123456(3)` | `a1234563` |
| [CV-6](test-vectors.md#cv-6) | `AB123402(A)` | `AB123402A` |
| [CV-7](test-vectors.md#cv-7) | `A123404(0)` | `A1234040` |
| [CV-8](test-vectors.md#cv-8) | `ABC12345(6)` | `ABC123456` |
| [CV-9](test-vectors.md#cv-9) | `A123456(B)` | `A123456B` |

## Example

`A123456(3)` is valid; its compact form is `A1234563`.
