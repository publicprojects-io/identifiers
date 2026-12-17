---
title: "Format: MyKad Number (NRIC) (Malaysia)"
identifier: malaysia-kad-pengenalan
version: 0.1.1
status: accepted
---

# Format: MyKad Number (NRIC) (Malaysia)

## Written format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Rules in brief

Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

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
| [CV-1](test-vectors.md#cv-1) | `800101-14-5678` | `800101145678` |
| [CV-2](test-vectors.md#cv-2) | `801301-14-5678` | `801301145678` |
| [CV-3](test-vectors.md#cv-3) | `800431-14-5678` | `800431145678` |
| [CV-4](test-vectors.md#cv-4) | `800101-14-567` | `80010114567` |
| [CV-5](test-vectors.md#cv-5) | `800101-14-567x` | `80010114567x` |
| [CV-6](test-vectors.md#cv-6) | `990229-14-5678` | `990229145678` |
| [CV-7](test-vectors.md#cv-7) | `800230-14-5678` | `800230145678` |

## Example

`800101-14-5678` is valid; its compact form is `800101145678`.
