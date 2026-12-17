---
title: "Format: National Identification Number (Thailand)"
identifier: prathet-thai-lek-prajam-tua-prachachon
version: 0.1.1
status: accepted
---

# Format: National Identification Number (Thailand)

## Written format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Rules in brief

Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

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
| [CV-1](test-vectors.md#cv-1) | `1-1017-00203-51-4` | `1101700203514` |
| [CV-2](test-vectors.md#cv-2) | `1-1017-00207-03-0` | `1101700207030` |
| [CV-3](test-vectors.md#cv-3) | `1-1017-00207-03` | `110170020703` |

## Example

`1-1017-00203-51-4` is valid; its compact form is `1101700203514`.
