---
title: "Format: Social Security Number (SSN) (United States)"
identifier: united-states-social-security-number
version: 0.1.1
status: accepted
---

# Format: Social Security Number (SSN) (United States)

## Written format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Rules in brief

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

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
| [CV-1](test-vectors.md#cv-1) | `123-45-6789` | `123456789` |
| [CV-2](test-vectors.md#cv-2) | `899-99-9999` | `899999999` |
| [CV-3](test-vectors.md#cv-3) | `000-12-3456` | `000123456` |
| [CV-4](test-vectors.md#cv-4) | `666-12-3456` | `666123456` |
| [CV-5](test-vectors.md#cv-5) | `900-12-3456` | `900123456` |
| [CV-6](test-vectors.md#cv-6) | `123-00-6789` | `123006789` |
| [CV-7](test-vectors.md#cv-7) | `123-45-0000` | `123450000` |
| [CV-8](test-vectors.md#cv-8) | `123-45-678` | `12345678` |
| [CV-9](test-vectors.md#cv-9) | `123-45-678x` | `12345678x` |
| [CV-10](test-vectors.md#cv-10) | `000-45-6789` | `000456789` |
| [CV-11](test-vectors.md#cv-11) | `666-45-6789` | `666456789` |
| [CV-12](test-vectors.md#cv-12) | `900-45-6789` | `900456789` |

## Example

`123-45-6789` is valid; its compact form is `123456789`.
