---
title: "Format: Unique Population Registry Code (CURP) (Mexico)"
identifier: mexico-clave-unica-de-registro-de-poblacion
version: 0.1.1
status: accepted
---

# Format: Unique Population Registry Code (CURP) (Mexico)

## Written format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Rules in brief

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.

This identifier has its own normalization; it is defined step by step in [algorithm.md](algorithm.md#custom-normalization).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `GODE561231HDFRRN00` | `GODE561231HDFRRN00` |

## Example

`GODE561231HDFRRN00` is valid; its compact form is `GODE561231HDFRRN00`.
