---
title: "Format: Swiss Social Security Number (AHV/AVS Number) (Switzerland)"
identifier: schweiz-ahv-nummer
version: 0.1.1
status: accepted
---

# Format: Swiss Social Security Number (AHV/AVS Number) (Switzerland)

## Written format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Rules in brief

Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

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
| [CV-1](test-vectors.md#cv-1) | `756.9217.0769.85` | `7569217076985` |
| [CV-2](test-vectors.md#cv-2) | `756.9217.0769.84` | `7569217076984` |
| [CV-3](test-vectors.md#cv-3) | `757.9217.0769.85` | `7579217076985` |
| [CV-4](test-vectors.md#cv-4) | `756.9217.0769.8` | `756921707698` |
| [CV-5](test-vectors.md#cv-5) | `756.9217.0769.8x` | `756921707698x` |
| [CV-6](test-vectors.md#cv-6) | `756.9217.0706.00` | `7569217070600` |
| [CV-7](test-vectors.md#cv-7) | `755.9217.0769.85` | `7559217076985` |

## Example

`756.9217.0769.85` is valid; its compact form is `7569217076985`.
