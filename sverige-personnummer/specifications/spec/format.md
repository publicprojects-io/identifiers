---
title: "Format: Personal Identity Number (Sweden)"
identifier: sverige-personnummer
version: 0.1.1
status: accepted
---

# Format: Personal Identity Number (Sweden)

## Written format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Rules in brief

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier as the validator reads it: separators removed (also removes "+"); nothing else is touched.

This identifier has its own normalization; it is defined step by step in [algorithm.md](algorithm.md#custom-normalization).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `811218-9876` | `8112189876` |
| [CV-2](test-vectors.md#cv-2) | `811228-9874` | `8112289874` |
| [CV-3](test-vectors.md#cv-3) | `19811228-9874` | `198112289874` |
| [CV-4](test-vectors.md#cv-4) | `811228-9875` | `8112289875` |
| [CV-5](test-vectors.md#cv-5) | `19810230-9874` | `198102309874` |
| [CV-6](test-vectors.md#cv-6) | `811228-987` | `811228987` |
| [CV-7](test-vectors.md#cv-7) | `81122x-9874` | `81122x9874` |
| [CV-8](test-vectors.md#cv-8) | `811218+9876` | `8112189876` |
| [CV-9](test-vectors.md#cv-9) | `811278-9873` | `8112789873` |
| [CV-10](test-vectors.md#cv-10) | `20000229-2399` | `200002292399` |
| [CV-11](test-vectors.md#cv-11) | `19000229-2399` | `190002292399` |
| [CV-12](test-vectors.md#cv-12) | `19811218-9877` | `198112189877` |

## Example

`811218-9876` is valid; its compact form is `8112189876`.
