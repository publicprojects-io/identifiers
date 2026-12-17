---
title: "Format: National Register Number (NRN) (Belgium)"
identifier: belgique-numero-de-registre-national
version: 0.1.0
status: accepted
---

# Format: National Register Number (NRN) (Belgium)

## Written format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Rules in brief

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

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
| [CV-1](test-vectors.md#cv-1) | `85.07.30-033.28` | `85073003328` |
| [CV-2](test-vectors.md#cv-2) | `85.07.30-033.29` | `85073003329` |
| [CV-3](test-vectors.md#cv-3) | `85.19.30-033.28` | `85193003328` |
| [CV-4](test-vectors.md#cv-4) | `85.07.32-033.28` | `85073203328` |
| [CV-5](test-vectors.md#cv-5) | `85.07.30-000.28` | `85073000028` |
| [CV-6](test-vectors.md#cv-6) | `85.07.30-033.2` | `8507300332` |
| [CV-7](test-vectors.md#cv-7) | `85.07.30-033.2x` | `8507300332x` |
| [CV-8](test-vectors.md#cv-8) | `20.01.01-001.37` | `20010100137` |
| [CV-9](test-vectors.md#cv-9) | `00.01.01-001.05` | `00010100105` |
| [CV-10](test-vectors.md#cv-10) | `85.27.30-033.71` | `85273003371` |
| [CV-11](test-vectors.md#cv-11) | `85.47.30-033.17` | `85473003317` |
| [CV-12](test-vectors.md#cv-12) | `85.00.00-001.38` | `85000000138` |
| [CV-13](test-vectors.md#cv-13) | `85.13.01-001.00` | `85130100100` |
| [CV-14](test-vectors.md#cv-14) | `85.07.30-000.61` | `85073000061` |

## Example

`85.07.30-033.28` is valid; its compact form is `85073003328`.
