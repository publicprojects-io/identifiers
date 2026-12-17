---
title: "Identifier: Personal Code (Latvia)"
identifier: latvija-personas-kods
version: 0.1.0
status: accepted
---

# Identifier: Personal Code (Latvia)

| | |
|---|---|
| Country | Latvia |
| Country (native) | Latvija |
| ISO 3166 code | `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

## Where it is found

Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust).
