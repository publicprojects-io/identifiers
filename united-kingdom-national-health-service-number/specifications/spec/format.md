---
title: "Format: National Health Service (NHS) Number (United Kingdom)"
identifier: united-kingdom-national-health-service-number
version: 0.1.0
status: accepted
---

# Format: National Health Service (NHS) Number (United Kingdom)

## Written format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Rules in brief

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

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
| [CV-1](test-vectors.md#cv-1) | `943 476 5919` | `9434765919` |
| [CV-2](test-vectors.md#cv-2) | `943 476 5900` | `9434765900` |
| [CV-3](test-vectors.md#cv-3) | `999 999 9999` | `9999999999` |
| [CV-4](test-vectors.md#cv-4) | `943 476 5918` | `9434765918` |
| [CV-5](test-vectors.md#cv-5) | `943 476 5960` | `9434765960` |
| [CV-6](test-vectors.md#cv-6) | `943 476 591` | `943476591` |
| [CV-7](test-vectors.md#cv-7) | `943 476 59190` | `94347659190` |
| [CV-8](test-vectors.md#cv-8) | `943 476 591X` | `943476591X` |

## Example

`943 476 5919` is valid; its compact form is `9434765919`.
