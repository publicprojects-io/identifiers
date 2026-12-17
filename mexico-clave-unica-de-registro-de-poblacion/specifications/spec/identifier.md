---
title: "Identifier: Unique Population Registry Code (CURP) (Mexico)"
identifier: mexico-clave-unica-de-registro-de-poblacion
version: 0.1.1
status: accepted
---

# Identifier: Unique Population Registry Code (CURP) (Mexico)

| | |
|---|---|
| Country | Mexico |
| Country (native) | México |
| ISO 3166 code | `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

## Where it is found

Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust).
