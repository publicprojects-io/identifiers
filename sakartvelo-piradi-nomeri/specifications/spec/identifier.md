---
title: "Identifier: Personal Number (Georgia)"
identifier: sakartvelo-piradi-nomeri
version: 0.1.0
status: accepted
---

# Identifier: Personal Number (Georgia)

| | |
|---|---|
| Country | Georgia |
| Country (native) | საქართველო (Sakartvelo) |
| ISO 3166 code | `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Where it is found

Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`sakartvelo-piradi-nomeri`](https://github.com/publicprojects-io/sakartvelo-piradi-nomeri/tree/main/implementations/rust).
